from rest_framework import serializers
from .models import ItemReport

class ItemReportSerializer(serializers.ModelSerializer):
    class Meta:
        model = ItemReport
        fields = '__all__'
