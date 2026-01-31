from rest_framework import status, generics, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth.models import User
from .models import UserProfile
from .serializers import (
    UserRegistrationSerializer, 
    UserLoginSerializer, 
    UserProfileSerializer,
    UserStatsSerializer
)


class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = UserRegistrationSerializer
    permission_classes = [permissions.AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        
        # Generate tokens
        refresh = RefreshToken.for_user(user)
        
        return Response({
            'user': {
                'id': user.id,
                'username': user.username,
                'email': user.email,
                'first_name': user.first_name,
                'last_name': user.last_name,
            },
            'tokens': {
                'refresh': str(refresh),
                'access': str(refresh.access_token),
            }
        }, status=status.HTTP_201_CREATED)


class LoginView(generics.GenericAPIView):
    serializer_class = UserLoginSerializer
    permission_classes = [permissions.AllowAny]

    def post(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data['user']
        
        # Generate tokens
        refresh = RefreshToken.for_user(user)
        
        return Response({
            'user': {
                'id': user.id,
                'username': user.username,
                'email': user.email,
                'first_name': user.first_name,
                'last_name': user.last_name,
            },
            'profile': UserProfileSerializer(user.userprofile).data,
            'tokens': {
                'refresh': str(refresh),
                'access': str(refresh.access_token),
            }
        })


class ProfileView(generics.RetrieveUpdateAPIView):
    serializer_class = UserProfileSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        return self.request.user.userprofile


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def verify_user(request):
    """Verify user and award karma bonus"""
    profile = request.user.userprofile
    if not profile.is_verified:
        profile.is_verified = True
        profile.add_karma(500)  # Verification bonus
        
        return Response({
            'message': 'User verified successfully!',
            'karma_awarded': 500,
            'new_karma': profile.karma,
            'new_tier': profile.tier
        })
    
    return Response({
        'message': 'User is already verified'
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def toggle_patrol(request):
    """Toggle community patrol status"""
    profile = request.user.userprofile
    profile.is_patrol_active = not profile.is_patrol_active
    
    if profile.is_patrol_active:
        profile.add_karma(10)  # Patrol activation bonus
        message = 'Community patrol activated! +10 karma awarded.'
    else:
        message = 'Community patrol deactivated.'
    
    profile.save()
    
    return Response({
        'message': message,
        'is_patrol_active': profile.is_patrol_active,
        'karma': profile.karma
    })


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def user_stats(request):
    """Get user statistics"""
    serializer = UserStatsSerializer(request.user.userprofile)
    return Response(serializer.data)