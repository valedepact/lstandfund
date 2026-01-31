import django_filters
from .models import ItemReport


class ItemReportFilter(django_filters.FilterSet):
    category = django_filters.ChoiceFilter(choices=ItemReport.CATEGORY_CHOICES)
    item_type = django_filters.ChoiceFilter(choices=ItemReport.TYPE_CHOICES)
    created_after = django_filters.DateTimeFilter(field_name='created_at', lookup_expr='gte')
    created_before = django_filters.DateTimeFilter(field_name='created_at', lookup_expr='lte')
    karma_min = django_filters.NumberFilter(field_name='karma_reward', lookup_expr='gte')
    karma_max = django_filters.NumberFilter(field_name='karma_reward', lookup_expr='lte')
    is_verified = django_filters.BooleanFilter()

    class Meta:
        model = ItemReport
        fields = ['category', 'item_type', 'status', 'is_verified']