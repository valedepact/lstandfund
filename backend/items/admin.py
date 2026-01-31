from django.contrib import admin
from .models import ItemReport, ItemImage, ItemView, ItemFavorite


@admin.register(ItemReport)
class ItemReportAdmin(admin.ModelAdmin):
    list_display = ['title', 'item_type', 'category', 'reporter', 'status', 'karma_reward', 'created_at']
    list_filter = ['item_type', 'category', 'status', 'is_verified', 'created_at']
    search_fields = ['title', 'description', 'reporter__username', 'location_name']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('Basic Info', {
            'fields': ('reporter', 'title', 'description', 'category', 'item_type', 'status')
        }),
        ('Location', {
            'fields': ('latitude', 'longitude', 'location_name')
        }),
        ('Media', {
            'fields': ('image', 'image_url')
        }),
        ('Details', {
            'fields': ('color', 'brand', 'size', 'karma_reward', 'is_verified')
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at', 'expires_at'),
            'classes': ('collapse',)
        }),
    )


@admin.register(ItemImage)
class ItemImageAdmin(admin.ModelAdmin):
    list_display = ['item', 'caption', 'created_at']
    list_filter = ['created_at']
    search_fields = ['item__title', 'caption']


@admin.register(ItemView)
class ItemViewAdmin(admin.ModelAdmin):
    list_display = ['item', 'viewer', 'ip_address', 'viewed_at']
    list_filter = ['viewed_at']
    search_fields = ['item__title', 'viewer__username']


@admin.register(ItemFavorite)
class ItemFavoriteAdmin(admin.ModelAdmin):
    list_display = ['user', 'item', 'created_at']
    list_filter = ['created_at']
    search_fields = ['user__username', 'item__title']