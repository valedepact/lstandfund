from django.urls import path
from . import views

urlpatterns = [
    path('feed/', views.get_feed, name='get_feed'),
    path('report/', views.report_item, name='report_item'),
    path('matches/', views.get_ai_matches, name='get_ai_matches'),
    path('matches/<int:match_id>/confirm/', views.confirm_match, name='confirm_match'),
    path('my-items/', views.get_user_items, name='get_user_items'),
    path('nearby/', views.get_nearby_items, name='get_nearby_items'),
]