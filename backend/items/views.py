from rest_framework import viewsets, permissions, status, generics
from rest_framework.decorators import api_view, permission_classes, action
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from rest_framework.filters import SearchFilter, OrderingFilter
from .models import ItemReport, ItemFavorite, ItemImage
from .serializers import ItemReportSerializer, ItemReportCreateSerializer, ItemFavoriteSerializer
from .filters import ItemReportFilter


class ItemReportViewSet(viewsets.ModelViewSet):
    queryset = ItemReport.objects.filter(status='active')
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, SearchFilter, OrderingFilter]
    filterset_class = ItemReportFilter
    search_fields = ['title', 'description', 'category', 'location_name']
    ordering_fields = ['created_at', 'karma_reward']
    ordering = ['-created_at']

    def get_serializer_class(self):
        if self.action == 'create':
            return ItemReportCreateSerializer
        return ItemReportSerializer

    def get_queryset(self):
        queryset = super().get_queryset()
        
        # Filter by item type
        item_type = self.request.query_params.get('type')
        if item_type:
            queryset = queryset.filter(item_type=item_type)
        
        # Filter by category
        category = self.request.query_params.get('category')
        if category:
            queryset = queryset.filter(category=category)
        
        # Filter by location (nearby items)
        lat = self.request.query_params.get('lat')
        lng = self.request.query_params.get('lng')
        radius = self.request.query_params.get('radius', 5.0)
        
        if lat and lng:
            lat = float(lat)
            lng = float(lng)
            radius = float(radius)
            
            # Simple bounding box calculation
            lat_range = radius / 111.0
            lng_range = radius / (111.0 * abs(lat))
            
            queryset = queryset.filter(
                latitude__range=[lat - lat_range, lat + lat_range],
                longitude__range=[lng - lng_range, lng + lng_range]
            )
        
        return queryset

    @action(detail=True, methods=['post'])
    def mark_resolved(self, request, pk=None):
        item = self.get_object()
        if item.reporter != request.user:
            return Response(
                {'error': 'You can only resolve your own items'},
                status=status.HTTP_403_FORBIDDEN
            )
        
        item.mark_resolved()
        return Response({'message': 'Item marked as resolved'})

    @action(detail=False, methods=['get'])
    def my_items(self, request):
        items = ItemReport.objects.filter(reporter=request.user).order_by('-created_at')
        serializer = self.get_serializer(items, many=True)
        return Response(serializer.data)

    @action(detail=False, methods=['get'])
    def nearby(self, request):
        lat = request.query_params.get('lat')
        lng = request.query_params.get('lng')
        radius = float(request.query_params.get('radius', 5.0))
        
        if not lat or not lng:
            return Response(
                {'error': 'Latitude and longitude are required'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        lat = float(lat)
        lng = float(lng)
        
        # Simple bounding box calculation
        lat_range = radius / 111.0
        lng_range = radius / (111.0 * abs(lat))
        
        items = ItemReport.objects.filter(
            status='active',
            latitude__range=[lat - lat_range, lat + lat_range],
            longitude__range=[lng - lng_range, lng + lng_range]
        ).exclude(reporter=request.user)
        
        serializer = self.get_serializer(items, many=True)
        return Response(serializer.data)


@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def get_categories(request):
    """Get available item categories"""
    categories = [choice[0] for choice in ItemReport.CATEGORY_CHOICES]
    return Response({'categories': categories})


class FavoriteListView(generics.ListAPIView):
    serializer_class = ItemFavoriteSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return ItemFavorite.objects.filter(user=self.request.user)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def toggle_favorite(request):
    """Toggle favorite status for an item"""
    item_id = request.data.get('item_id')
    
    try:
        item = ItemReport.objects.get(id=item_id)
    except ItemReport.DoesNotExist:
        return Response(
            {'error': 'Item not found'},
            status=status.HTTP_404_NOT_FOUND
        )
    
    favorite, created = ItemFavorite.objects.get_or_create(
        user=request.user,
        item=item
    )
    
    if not created:
        favorite.delete()
        return Response({'favorited': False})
    
    return Response({'favorited': True})


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def upload_image(request):
    """Upload additional images for items"""
    item_id = request.data.get('item_id')
    image = request.FILES.get('image')
    caption = request.data.get('caption', '')
    
    if not item_id or not image:
        return Response(
            {'error': 'item_id and image are required'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    try:
        item = ItemReport.objects.get(id=item_id, reporter=request.user)
    except ItemReport.DoesNotExist:
        return Response(
            {'error': 'Item not found or you do not have permission'},
            status=status.HTTP_404_NOT_FOUND
        )
    
    item_image = ItemImage.objects.create(
        item=item,
        image=image,
        caption=caption
    )
    
    return Response({
        'id': item_image.id,
        'image_url': item_image.image.url,
        'caption': item_image.caption
    }, status=status.HTTP_201_CREATED)