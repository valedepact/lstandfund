from django.db import models
from django.contrib.auth.models import User
from django.db.models.signals import post_save
from django.dispatch import receiver


class UserProfile(models.Model):
    TIER_CHOICES = [
        ('Bronze', 'Bronze'),
        ('Silver', 'Silver'),
        ('Gold', 'Gold'),
        ('Platinum', 'Platinum'),
    ]
    
    user = models.OneToOneField(User, on_delete=models.CASCADE)
    karma = models.IntegerField(default=0)
    is_verified = models.BooleanField(default=False)
    tier = models.CharField(max_length=20, choices=TIER_CHOICES, default='Bronze')
    items_returned = models.IntegerField(default=0)
    trust_level = models.CharField(max_length=20, default='Bronze')
    phone_number = models.CharField(max_length=15, blank=True, null=True)
    location = models.CharField(max_length=255, blank=True, null=True)
    bio = models.TextField(blank=True, null=True)
    avatar = models.ImageField(upload_to='avatars/', blank=True, null=True)
    is_patrol_active = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def update_tier(self):
        """Update user tier based on karma points"""
        if self.karma >= 5000:
            self.tier = 'Platinum'
            self.trust_level = 'Platinum'
        elif self.karma >= 2000:
            self.tier = 'Gold'
            self.trust_level = 'Gold'
        elif self.karma >= 1000:
            self.tier = 'Silver'
            self.trust_level = 'Silver'
        else:
            self.tier = 'Bronze'
            self.trust_level = 'Bronze'
        self.save()

    def add_karma(self, amount):
        """Add karma and update tier"""
        self.karma += amount
        self.update_tier()

    def __str__(self):
        return f"{self.user.username} - {self.tier} ({self.karma} karma)"


@receiver(post_save, sender=User)
def create_user_profile(sender, instance, created, **kwargs):
    """Create UserProfile when User is created"""
    if created:
        UserProfile.objects.create(user=instance)


@receiver(post_save, sender=User)
def save_user_profile(sender, instance, **kwargs):
    """Save UserProfile when User is saved"""
    if hasattr(instance, 'userprofile'):
        instance.userprofile.save()