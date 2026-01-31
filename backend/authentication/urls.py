from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from . import views

urlpatterns = [
    path('register/', views.RegisterView.as_view(), name='register'),
    path('login/', views.LoginView.as_view(), name='login'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('profile/', views.ProfileView.as_view(), name='profile'),
    path('verify/', views.verify_user, name='verify_user'),
    path('patrol/toggle/', views.toggle_patrol, name='toggle_patrol'),
    path('stats/', views.user_stats, name='user_stats'),
]