from celery import shared_task
from django.utils import timezone
from .models import SmartMatch
from items.models import ItemReport
import logging

logger = logging.getLogger(__name__)


def simulate_ai_comparison(lost_item, found_item):
    """
    Mock AI logic for matching items
    In production, this would use ML models for image/text similarity
    """
    score = 0.0
    
    # Title similarity (simple keyword matching)
    lost_keywords = set(lost_item.title.lower().split())
    found_keywords = set(found_item.title.lower().split())
    intersection = lost_keywords.intersection(found_keywords)
    
    if intersection:
        score += len(intersection) / max(len(lost_keywords), len(found_keywords)) * 0.4
    
    # Category match is strong signal
    if lost_item.category == found_item.category:
        score += 0.3
    
    # Brand match
    if lost_item.brand and found_item.brand:
        if lost_item.brand.lower() == found_item.brand.lower():
            score += 0.2
    
    # Color match
    if lost_item.color and found_item.color:
        if lost_item.color.lower() == found_item.color.lower():
            score += 0.1
    
    # Location proximity (simplified)
    lat_diff = abs(lost_item.latitude - found_item.latitude)
    lng_diff = abs(lost_item.longitude - found_item.longitude)
    
    if lat_diff < 0.01 and lng_diff < 0.01:  # Very close
        score += 0.2
    elif lat_diff < 0.05 and lng_diff < 0.05:  # Nearby
        score += 0.1
    
    # Time proximity (items reported close in time)
    time_diff = abs((lost_item.created_at - found_item.created_at).days)
    if time_diff <= 1:
        score += 0.1
    elif time_diff <= 7:
        score += 0.05
    
    return min(score, 0.99)  # Cap at 99%


@shared_task
def run_ai_matcher(lost_item_id):
    """
    Background task to find matches for a lost item
    """
    try:
        lost_item = ItemReport.objects.get(id=lost_item_id, item_type='lost')
        
        # Find potential matches in the same category
        potential_finds = ItemReport.objects.filter(
            item_type='found',
            category=lost_item.category,
            status='active'
        ).exclude(reporter=lost_item.reporter)
        
        matches_created = 0
        
        for found_item in potential_finds:
            # Skip if match already exists
            if SmartMatch.objects.filter(
                lost_item=lost_item, 
                found_item=found_item
            ).exists():
                continue
            
            confidence = simulate_ai_comparison(lost_item, found_item)
            
            # Only create matches above threshold
            if confidence > 0.65:
                match_reason = f"Category match: {lost_item.category}"
                if lost_item.brand and found_item.brand:
                    match_reason += f", Brand: {lost_item.brand}"
                
                SmartMatch.objects.create(
                    lost_item=lost_item,
                    found_item=found_item,
                    confidence_score=confidence,
                    match_reason=match_reason
                )
                matches_created += 1
        
        logger.info(f"Created {matches_created} matches for item {lost_item_id}")
        return f"Created {matches_created} matches"
        
    except ItemReport.DoesNotExist:
        logger.error(f"Lost item {lost_item_id} not found")
        return "Item not found"
    except Exception as e:
        logger.error(f"Error in AI matcher: {str(e)}")
        return f"Error: {str(e)}"


@shared_task
def cleanup_old_matches():
    """
    Clean up old unconfirmed matches (run daily)
    """
    cutoff_date = timezone.now() - timezone.timedelta(days=30)
    
    old_matches = SmartMatch.objects.filter(
        created_at__lt=cutoff_date,
        is_confirmed=False
    )
    
    count = old_matches.count()
    old_matches.delete()
    
    logger.info(f"Cleaned up {count} old matches")
    return f"Cleaned up {count} old matches"