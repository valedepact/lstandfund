from rest_framework import serializers
from .models import SmartMatch, MatchFeedback
from items.serializers import ItemReportSerializer


class SmartMatchSerializer(serializers.ModelSerializer):
    lost_item = ItemReportSerializer(read_only=True)
    found_item = ItemReportSerializer(read_only=True)
    confidence_percentage = serializers.SerializerMethodField()

    class Meta:
        model = SmartMatch
        fields = [
            'id', 'lost_item', 'found_item', 'confidence_score', 
            'confidence_percentage', 'is_confirmed', 'match_reason',
            'created_at', 'confirmed_at', 'confirmed_by'
        ]

    def get_confidence_percentage(self, obj):
        return int(obj.confidence_score * 100)


class MatchFeedbackSerializer(serializers.ModelSerializer):
    class Meta:
        model = MatchFeedback
        fields = ['id', 'match', 'feedback_type', 'comment', 'created_at']
        read_only_fields = ['user', 'created_at']

    def create(self, validated_data):
        validated_data['user'] = self.context['request'].user
        return super().create(validated_data)