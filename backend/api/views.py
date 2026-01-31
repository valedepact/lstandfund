from django.shortcuts import get_object_or_404
from rest_framework import status, viewsets, permissions
from rest_framework.decorators import api_view, permission_classes, action
from rest_framework.response import Response
from rest_framework.filters import SearchFilter, OrderingFilter
from django_filters.rest_framework import DjangoFilterBackend
from items.models import ItemReport
# from matching.models import SmartMatch
from authentication.models import UserProfile
from items.serializers import ItemReportSerializer
# from matching.serializers import SmartMatchSerializer


@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def get_feed(request):
    """
    Requirement 2 & 4: Returns items sorted by recency and proximity
    """
    items = ItemReport.objects.filter(status='active').order_by('-created_at')
    
    # Apply filters
    item_type = request.GET.get('type')
    category = request.GET.get('category')
    
    if item_type:
        items = items.filter(item_type=item_type)
    if category:
        items = items.filter(category=category)
    
    # Serialize data
    serializer = ItemReportSerializer(items, many=True, context={'request': request})
    
    return Response({
        "count": items.count(),
        "items": serializer.data
    })


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def report_item(request):
    """
    Allows users to post new lost or found items
    """
    serializer = ItemReportSerializer(data=request.data, context={'request': request})
    
    if serializer.is_valid():
        item = serializer.save(reporter=request.user)
        
        # Trigger AI matching for lost items
        if item.item_type == 'lost':
            from matching.tasks import run_ai_matcher
            run_ai_matcher.delay(item.id)
        
        return Response({
            "status": "success",
            "message": "Item reported successfully!",
            "item": ItemReportSerializer(item, context={'request': request}).data
        }, status=status.HTTP_201_CREATED)
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_ai_matches(request):
    """
    Get AI matches for the current user's lost items
    """
    user_lost_items = ItemReport.objects.filter(
        reporter=request.user,
        item_type='lost',
        status='active'
    )
    
    matches = SmartMatch.objects.filter(
        lost_item__in=user_lost_items,
        confidence_score__gte=0.65
    ).order_by('-confidence_score')
    
    serializer = SmartMatchSerializer(matches, many=True, context={'request': request})
    
    return Response({
        "count": matches.count(),
        "matches": serializer.data
    })


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def confirm_match(request, match_id):
    """
    Requirement 5: Confirm a match and award Karma
    """
    match = get_object_or_404(SmartMatch, id=match_id)
    
    # Verify user owns the lost item
    if match.lost_item.reporter != request.user:
        return Response({
            "error": "You can only confirm matches for your own items"
        }, status=status.HTTP_403_FORBIDDEN)
    
    if not match.is_confirmed:
        match.is_confirmed = True
        match.save()
        
        # Award karma to the finder
        finder_profile = match.found_item.reporter.userprofile
        reward_amount = match.found_item.karma_reward
        finder_profile.add_karma(reward_amount)
        finder_profile.items_returned += 1
        finder_profile.save()
        
        # Mark both items as resolved
        match.lost_item.mark_resolved()
        match.found_item.mark_resolved()
        
        return Response({
            "status": "success",
            "message": f"Match confirmed! {reward_amount} Karma awarded to the finder.",
            "finder_new_tier": finder_profile.tier,
            "finder_new_karma": finder_profile.karma
        })
    
    return Response({
        "error": "Match already confirmed"
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_user_items(request):
    """
    Get current user's reported items
    """
    items = ItemReport.objects.filter(reporter=request.user).order_by('-created_at')
    serializer = ItemReportSerializer(items, many=True, context={'request': request})
    
    return Response({
        "count": items.count(),
        "items": serializer.data
    })


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_nearby_items(request):
    """
    Get items near user's location (simplified version)
    """
    lat = request.GET.get('lat')
    lng = request.GET.get('lng')
    radius = float(request.GET.get('radius', 5.0))  # Default 5km radius
    
    if not lat or not lng:
        return Response({
            "error": "Latitude and longitude are required"
        }, status=status.HTTP_400_BAD_REQUEST)
    
    lat = float(lat)
    lng = float(lng)
    
    # Simple bounding box calculation (for production, use PostGIS)
    lat_range = radius / 111.0  # Rough conversion
    lng_range = radius / (111.0 * abs(lat))
    
    items = ItemReport.objects.filter(
        status='active',
        latitude__range=[lat - lat_range, lat + lat_range],
        longitude__range=[lng - lng_range, lng + lng_range]
    ).exclude(reporter=request.user)
    
    serializer = ItemReportSerializer(items, many=True, context={'request': request})
    
    return Response({
        "count": items.count(),
        "items": serializer.data
    })