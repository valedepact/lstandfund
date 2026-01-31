from rest_framework import serializers
from .models import ItemReport, ItemImage, ItemFavorite
from authentication.serializers import UserStatsSerializer


class ItemImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ItemImage
        fields = ['id', 'image', 'caption', 'created_at']


class ItemReportSerializer(serializers.ModelSerializer):
    reporter_name = serializers.CharField(source='reporter.username', read_only=True)
    reporter_karma = serializers.IntegerField(source='reporter.userprofile.karma', read_only=True)
    reporter_verified = serializers.BooleanField(source='reporter.userprofile.is_verified', read_only=True)
    additional_images = ItemImageSerializer(many=True, read_only=True)
    is_favorited = serializers.SerializerMethodField()
    distance = serializers.SerializerMethodField()

    class Meta:
        model = ItemReport
        fields = [
            'id', 'title', 'description', 'category', 'item_type', 'status',
            'latitude', 'longitude', 'location_name', 'image', 'image_url',
            'karma_reward', 'is_verified', 'color', 'brand', 'size',
            'created_at', 'updated_at', 'expires_at',
            'reporter_name', 'reporter_karma', 'reporter_verified',
            'additional_images', 'is_favorited', 'distance'
        ]
        read_only_fields = ['reporter', 'created_at', 'updated_at']

    def get_is_favorited(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return ItemFavorite.objects.filter(user=request.user, item=obj).exists()
        return False

    def get_distance(self, obj):
        # This would calculate distance from user's location
        # For now, return None - implement with user's current location
        return None

    def create(self, validated_data):
        # Set reporter to current user
        validated_data['reporter'] = self.context['request'].user
        return super().create(validated_data)


class ItemReportCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = ItemReport
        fields = [
            'title', 'description', 'category', 'item_type',
            'latitude', 'longitude', 'location_name', 'image', 'image_url',
            'karma_reward', 'color', 'brand', 'size'
        ]

    def create(self, validated_data):
        validated_data['reporter'] = self.context['request'].user
        return super().create(validated_data)


class ItemFavoriteSerializer(serializers.ModelSerializer):
    item = ItemReportSerializer(read_only=True)

    class Meta:
        model = ItemFavorite
        fields = ['id', 'item', 'created_at']