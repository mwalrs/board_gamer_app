import 'package:board_gamer_app/presentation/widgets/rating/rating_submit_widget.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/rating_display.dart';
import '../../domain/entities/rating_submit.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/rating_repository.dart';
import '../../domain/usecases/rating_submit_usecase.dart';
import '../../presentation/widgets/rating/average_ratings_display.dart';
import '../../presentation/screens/delay_submit_screen.dart';
import '../../presentation/widgets/food/food_action_notification_banner.dart';
import '../../presentation/widgets/food/food_process_status_card.dart';
import '../../presentation/widgets/food/voting_reminder_banner.dart';
import '../../presentation/widgets/game_selection/event_notice_box.dart';
import '../../presentation/widgets/rating/rating_display_widget.dart';
import '../../presentation/screens/game_proposal_screen.dart';
import '../../presentation/screens/game_selection_screen.dart';
import '../../presentation/screens/game_tie_screen.dart';
import 'package:board_gamer_app/domain/entities/game_proposal.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/repositories/firestore_game_proposal_repository.dart';
import '../../domain/usecases/game_proposal_usecases.dart';

import '../screens/food_overview_screen.dart';
import '../screens/food_voting_screen.dart';
import 'game_selection/game_tie_notice_box.dart';
import '../../domain/usecases/game_voting_usecases.dart';


enum TestWidget {
  delaySubmitScreen,
  foodOverviewScreen,
  foodVotingScreen,
  gameProposalScreen,
  gameSelectionScreen,
  gameTieScreen,
  foodActionNotificationBanner,
  foodProcessStatusCard,
  votingReminderBanner,
  eventNoticeBox,
  gameTieNoticeBox,
  averageRatingsDisplay,
  ratingDisplayWidget,
  ratingSubmitWidget,
}

class StartScreenTest extends StatelessWidget {
  const StartScreenTest({super.key});

  static const testWidget = TestWidget.gameSelectionScreen;

  static const _games = [
    GameProposal(id: '1', name: 'Catan', suggestedBy: 'anna', voterIds: ['anna']),
    GameProposal(id: '2', name: 'Carcassonne', suggestedBy: 'ben', voterIds: ['ben']),
    GameProposal(id: '3', name: 'Heroquest', suggestedBy: 'cem', voterIds: ['cem']),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: switch (testWidget) {

        TestWidget.delaySubmitScreen => const DelaySubmitScreen(
          eventId: 'test_event_123',
          currentUserId: 'test_user_123',
        ),
        TestWidget.foodOverviewScreen => FoodOverviewScreen(
          eventId: 'test-event-id',
          currentUserId: 'test-user-id',
          eventDateTime: DateTime(2026, 12, 10, 18, 0),
          hostName: 'Test Host',
          foodStatus: TaskStatus.pending,
          selectedRestaurantName: null,
          isVotingOpen: true,
          isCurrentUserHost: false,
          submitVoteUseCase: null,
        ),
        TestWidget.foodVotingScreen => FoodVotingScreen(
          eventId: 'test-event-id',
          currentUserId: 'test-user-id',
          eventDateTime: DateTime(2026, 12, 10, 18, 0),
          hostName: 'Test Host',
          deadlineText: null,
          initialSelectedCuisine: null,
          submitVoteUseCase: null,
        ),
        TestWidget.gameProposalScreen => GameProposalScreen(
          //Firestore
          usecases: GameProposalUsecases(
            FirestoreGameProposalRepository(FirebaseFirestore.instance),
          ),
          eventId: 'testEvent', // Testwert
          userId: 'testUser', // Testwert
        ),
        TestWidget.gameSelectionScreen => GameSelectionScreen(games: _games, usecases: GameVotingUsecases(FirestoreGameProposalRepository(FirebaseFirestore.instance),
        ),
        eventId: 'testEvent', //Testwert
        userId: 'testUser', //Testwert
        ),
        TestWidget.gameTieScreen => const GameTieScreen(tiedGames: _games, hostName: 'Alex'),
        TestWidget.foodActionNotificationBanner =>
            FoodActionNotificationBanner(
              eventDateTime: DateTime.now().subtract(const Duration(hours: 3)),
              foodStatus: TaskStatus.pending,
              isCurrentUserHost: true,
              hasCurrentUserVoted: false,
            ),
        TestWidget.foodProcessStatusCard => const FoodProcessStatusCard(
          foodStatus: TaskStatus.pending,
          hostName: 'Alex',
        ),
        TestWidget.votingReminderBanner => const VotingReminderBanner(
          hostName: 'Alex',
        ),
        TestWidget.eventNoticeBox => const EventNoticeBox(),
        TestWidget.gameTieNoticeBox => GameTieNoticeBox(
          tiedGames: const [
            GameProposal(
              id: '1',
              name: 'Catan',
              suggestedBy: 'Anna',
              voterIds: ['Anna', 'Ben'],
            ),
            GameProposal(
              id: '2',
              name: 'Carcassonne',
              suggestedBy: 'Ben',
              voterIds: ['Anna', 'Ben'],
            ),
          ],
        ),
        TestWidget.averageRatingsDisplay => const AverageRatingsDisplay(
          averageHost: 4.5,
          hostReviewCount: 12,
          averageFood: 4.0,
          foodReviewCount: 10,
          averageEvening: 3.5,
          eveningReviewCount: 8,
        ),
        TestWidget.ratingDisplayWidget => const RatingDisplayWidget(
          averageRating: 4.5,
          reviewCount: 12,
        ),
        TestWidget.ratingSubmitWidget => RatingSubmitWidget(
          eventId: 'test-event-id',
          reviewerId: 'test-user-id',
          submitRatingUseCase: RatingSubmitUseCase(
            FakeRatingRepository(),
          ),
        ),
      },
    );

  }
}

class FakeRatingRepository implements RatingRepository {
  @override
  Future<void> saveRating(RatingSubmit rating) async {

  }

  @override
  Future<List<RatingDisplay>> getRatings(String eventId) async {
    return [];
  }
}