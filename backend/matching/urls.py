from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'matches', views.SmartMatchViewSet, basename='smartmatch')

urlpatterns = [
    path('', include(router.urls)),
    path('items/<int:item_id>/matches/', views.get_matches_for_item, name='item_matches'),
    path('feedback/', views.provide_feedback, name='match_feedback'),
]