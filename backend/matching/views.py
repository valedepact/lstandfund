from rest_framework import viewsets, permissions, status
from rest_framework.decorators import api_view, permission_classes, action
from rest_framework.response import Response
from django.shortcuts import get_object_or_404
from .models import SmartMatch, MatchFeedback
from .serializers import SmartMatchSerializer, MatchFeedbackSerializer
from items.models import ItemReport


class SmartMatchViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = SmartMatchSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Only show matches for user's lost items
        user_lost_items = ItemReport.objects.filter(
            reporter=self.request.user,
            item_type='lost',
            status='active'
        )
        return SmartMatch.objects.filter(
            lost_item__in=user_lost_items,
            confidence_score__gte=0.65
        ).order_by('-confidence_score')

    @action(detail=True, methods=['post'])
    def confirm(self, request, pk=None):
        """Confirm a match and award karma"""
        match = self.get_object()
        
        # Verify user owns the lost item
        if match.lost_item.reporter != request.user:
            return Response(
                {'error': 'You can only confirm matches for your own items'},
                status=status.HTTP_403_FORBIDDEN
            )
        
        if match.confirm_match(request.user):
            return Response({
                'message': f'Match confirmed! {match.found_item.karma_reward} Karma awarded to finder.',
                'finder_new_karma': match.found_item.reporter.userprofile.karma,
                'finder_new_tier': match.found_item.reporter.userprofile.tier
            })
        
        return Response(
            {'error': 'Match already confirmed'},
            status=status.HTTP_400_BAD_REQUEST
        )


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_matches_for_item(request, item_id):
    """Get matches for a specific item"""
    try:
        item = ItemReport.objects.get(id=item_id, reporter=request.user)
    except ItemReport.DoesNotExist:
        return Response(
            {'error': 'Item not found'},
            status=status.HTTP_404_NOT_FOUND
        )
    
    if item.item_type == 'lost':
        matches = SmartMatch.objects.filter(
            lost_item=item,
            confidence_score__gte=0.65
        )
    else:
        matches = SmartMatch.objects.filter(
            found_item=item,
            confidence_score__gte=0.65
        )
    
    serializer = SmartMatchSerializer(matches, many=True, context={'request': request})
    return Response(serializer.data)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def provide_feedback(request):
    """Provide feedback on match quality"""
    serializer = MatchFeedbackSerializer(data=request.data, context={'request': request})
    
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)