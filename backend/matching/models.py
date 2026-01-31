from django.db import models
from django.core.validators import MinValueValidator, MaxValueValidator
from items.models import ItemReport


class SmartMatch(models.Model):
    """AI Matching Result between lost and found items"""
    lost_item = models.ForeignKey(
        ItemReport, 
        on_delete=models.CASCADE, 
        related_name='matches_as_lost'
    )
    found_item = models.ForeignKey(
        ItemReport, 
        on_delete=models.CASCADE, 
        related_name='matches_as_found'
    )
    confidence_score = models.FloatField(
        validators=[MinValueValidator(0.0), MaxValueValidator(1.0)]
    )
    is_confirmed = models.BooleanField(default=False)
    match_reason = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    confirmed_at = models.DateTimeField(null=True, blank=True)
    confirmed_by = models.ForeignKey(
        'auth.User', 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True,
        related_name='confirmed_matches'
    )

    class Meta:
        unique_together = ['lost_item', 'found_item']
        ordering = ['-confidence_score', '-created_at']

    def __str__(self):
        return f"Match: {self.lost_item.title} <-> {self.found_item.title} ({self.confidence_score:.2f})"

    def confirm_match(self, user):
        """Confirm the match and award karma"""
        if self.is_confirmed:
            return False
        
        self.is_confirmed = True
        self.confirmed_by = user
        self.confirmed_at = timezone.now()
        self.save()
        
        # Award karma to finder
        finder_profile = self.found_item.reporter.userprofile
        reward_amount = self.found_item.karma_reward
        finder_profile.add_karma(reward_amount)
        finder_profile.items_returned += 1
        finder_profile.save()
        
        # Mark items as resolved
        self.lost_item.mark_resolved()
        self.found_item.mark_resolved()
        
        return True


class MatchFeedback(models.Model):
    """User feedback on match quality"""
    FEEDBACK_CHOICES = [
        ('correct', 'Correct Match'),
        ('incorrect', 'Incorrect Match'),
        ('partial', 'Partial Match'),
    ]
    
    match = models.OneToOneField(SmartMatch, on_delete=models.CASCADE, related_name='feedback')
    user = models.ForeignKey('auth.User', on_delete=models.CASCADE)
    feedback_type = models.CharField(max_length=10, choices=FEEDBACK_CHOICES)
    comment = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Feedback: {self.feedback_type} for {self.match}"