from django.db import models
from django.contrib.auth.models import User
from items.models import ItemReport


class Notification(models.Model):
    TYPE_CHOICES = [
        ('match_found', 'Match Found'),
        ('item_nearby', 'Item Nearby'),
        ('match_confirmed', 'Match Confirmed'),
        ('karma_awarded', 'Karma Awarded'),
        ('message_received', 'Message Received'),
        ('system', 'System Notification'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='notifications')
    notification_type = models.CharField(max_length=20, choices=TYPE_CHOICES)
    title = models.CharField(max_length=200)
    message = models.TextField()
    is_read = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    
    # Optional related objects
    related_item = models.ForeignKey(ItemReport, on_delete=models.CASCADE, null=True, blank=True)
    action_url = models.URLField(blank=True, null=True)
    
    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.user.username}: {self.title}"

    def mark_as_read(self):
        self.is_read = True
        self.save()


class ProximityAlert(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='proximity_alerts')
    item = models.ForeignKey(ItemReport, on_delete=models.CASCADE)
    distance = models.FloatField()  # Distance in meters
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    last_triggered = models.DateTimeField(null=True, blank=True)

    class Meta:
        unique_together = ['user', 'item']

    def __str__(self):
        return f"Alert for {self.user.username}: {self.item.title} ({self.distance}m)"