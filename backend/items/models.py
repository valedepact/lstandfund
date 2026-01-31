from django.db import models
from django.contrib.auth.models import User
from django.core.validators import MinValueValidator, MaxValueValidator


class ItemReport(models.Model):
    TYPE_CHOICES = [
        ('lost', 'Lost'),
        ('found', 'Found'),
    ]
    
    CATEGORY_CHOICES = [
        ('Electronics', 'Electronics'),
        ('Pets', 'Pets'),
        ('Clothing', 'Clothing'),
        ('Jewelry', 'Jewelry'),
        ('Documents', 'Documents'),
        ('Keys', 'Keys'),
        ('Personal Items', 'Personal Items'),
        ('Other', 'Other'),
    ]
    
    STATUS_CHOICES = [
        ('active', 'Active'),
        ('resolved', 'Resolved'),
        ('expired', 'Expired'),
        ('flagged', 'Flagged'),
    ]

    reporter = models.ForeignKey(User, on_delete=models.CASCADE, related_name='reported_items')
    title = models.CharField(max_length=200)
    description = models.TextField()
    category = models.CharField(max_length=100, choices=CATEGORY_CHOICES)
    item_type = models.CharField(max_length=5, choices=TYPE_CHOICES)
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='active')
    
    # Location data
    latitude = models.FloatField()
    longitude = models.FloatField()
    location_name = models.CharField(max_length=255)
    
    # Images
    image = models.ImageField(upload_to='items/', blank=True, null=True)
    image_url = models.URLField(blank=True, null=True)  # For external images
    
    # Rewards and verification
    karma_reward = models.IntegerField(default=100, validators=[MinValueValidator(10), MaxValueValidator(1000)])
    is_verified = models.BooleanField(default=False)
    
    # Metadata
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    expires_at = models.DateTimeField(null=True, blank=True)
    
    # Additional fields for better matching
    color = models.CharField(max_length=50, blank=True, null=True)
    brand = models.CharField(max_length=100, blank=True, null=True)
    size = models.CharField(max_length=50, blank=True, null=True)
    
    class Meta:
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['item_type', 'category']),
            models.Index(fields=['latitude', 'longitude']),
            models.Index(fields=['created_at']),
        ]

    def __str__(self):
        return f"{self.item_type.upper()}: {self.title}"

    @property
    def image_url_or_default(self):
        """Return image URL or uploaded image URL"""
        if self.image_url:
            return self.image_url
        elif self.image:
            return self.image.url
        return None

    def mark_resolved(self):
        """Mark item as resolved"""
        self.status = 'resolved'
        self.save()


class ItemImage(models.Model):
    """Additional images for items"""
    item = models.ForeignKey(ItemReport, on_delete=models.CASCADE, related_name='additional_images')
    image = models.ImageField(upload_to='items/additional/')
    caption = models.CharField(max_length=255, blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Image for {self.item.title}"


class ItemView(models.Model):
    """Track item views for analytics"""
    item = models.ForeignKey(ItemReport, on_delete=models.CASCADE, related_name='views')
    viewer = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    ip_address = models.GenericIPAddressField()
    viewed_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ['item', 'viewer', 'ip_address']

    def __str__(self):
        return f"View of {self.item.title}"


class ItemFavorite(models.Model):
    """User favorites/bookmarks"""
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='favorites')
    item = models.ForeignKey(ItemReport, on_delete=models.CASCADE, related_name='favorited_by')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ['user', 'item']

    def __str__(self):
        return f"{self.user.username} favorited {self.item.title}"