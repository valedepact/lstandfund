import '../models/lostmodel.dart';

final List<LostItem> mockItems = [
  LostItem(
    id: '1',
    type: 'lost',
    title: 'Blue MacBook Pro',
    location: 'Gate 4, Airport',
    time: '2h ago',
    image: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
    karma: 150,
    description: 'Silver 14-inch with a small scratch on the logo. Left near the charging station.',
    top: 0.3,
    left: 0.2,
  ),
  LostItem(
    id: '2',
    type: 'found',
    title: 'Golden Retriever',
    location: 'Oak Street Park',
    time: '45m ago',
    image: 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=400',
    karma: 300,
    description: 'Found wandering near the fountain. Very friendly, wearing a blue collar.',
    top: 0.5,
    left: 0.6,
  ),
];