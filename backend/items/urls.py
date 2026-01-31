from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'reports', views.ItemReportViewSet)

urlpatterns = [
    path('', include(router.urls)),
    path('categories/', views.get_categories, name='get_categories'),
    path('favorites/', views.FavoriteListView.as_view(), name='favorites_list'),
    path('favorites/toggle/', views.toggle_favorite, name='toggle_favorite'),
    path('upload-image/', views.upload_image, name='upload_image'),
]