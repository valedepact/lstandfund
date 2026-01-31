from django.contrib import admin
from .models import UserProfile


@admin.register(UserProfile)
class UserProfileAdmin(admin.ModelAdmin):
    list_display = ['user', 'karma', 'tier', 'is_verified', 'items_returned', 'is_patrol_active']
    list_filter = ['tier', 'is_verified', 'is_patrol_active', 'created_at']
    search_fields = ['user__username', 'user__email']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('User Info', {
            'fields': ('user', 'phone_number', 'location', 'bio', 'avatar')
        }),
        ('Karma & Trust', {
            'fields': ('karma', 'tier', 'trust_level', 'is_verified', 'items_returned')
        }),
        ('Activity', {
            'fields': ('is_patrol_active',)
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )