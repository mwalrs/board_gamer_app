import 'package:board_gamer_app/presentation/widgets/rating/rating_submit_widget.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/rating_display.dart';
import '../../domain/entities/rating_submit.dart';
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

  static const testWidget = TestWidget.gameProposalScreen;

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

    return switch (testWidget) {
      TestWidget.icon => Icon(
        Icons.casino,
        size: 100,
        color: BoardGameColors.accent500,
      ),
      TestWidget.title => Text(
        'Board Gamer',
        style: textTheme.displayMedium,
        textAlign: TextAlign.center,
      ),
      TestWidget.divider => Divider(
        height: 2,
        thickness: 2,
        color: BoardGameColors.divider,
      ),
      TestWidget.description => Text(
        'Wir erinnern dich 15 Minuten vor jedem Spieleabend - auch wenn die App zu ist.',
        style: textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
      TestWidget.button => ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.arrow_forward),
        label: const Text("Los geht's"),
        iconAlignment: IconAlignment.end,
      ),
      TestWidget.averageRatingsDisplay => const AverageRatingsDisplay(
        averageHost: 4.5,
        hostReviewCount: 12,
        averageFood: 4.0,
        foodReviewCount: 10,
        averageEvening: 3.5,
        eveningReviewCount: 8,
      ),
      TestWidget.delaySubmitScreen => const DelaySubmitScreen(
        eventId: 'test_event_123',
        currentUserId: 'test_user_123',
      ),
      TestWidget.ratingDisplay => const RatingDisplay(
        averageRating: 4.5,
        reviewCount: 12,
      ),
      TestWidget.ratingDisplayWidget => const RatingDisplayWidget(
        averageRating: 4.5,
        reviewCount: 12,
      ),
      TestWidget.ratingSubmitWidget => throw UnimplementedError(
        'RatingSubmitWidget benötigt einen RatingSubmitUseCase.',
      ),
      TestWidget.cuisineRadioList => throw UnimplementedError(
        'CuisineRadioList benötigt selectedCuisine und onChanged.',
      ),
      TestWidget.foodActionNotificationBanner => FoodActionNotificationBanner(
        eventDateTime: DateTime(2026, 12, 7, 18, 30),
        foodStatus: 'pending',
        isCurrentUserHost: false,
        hasCurrentUserVoted: false,
      ),
      TestWidget.foodProcessStatusCard => const FoodProcessStatusCard(
        foodStatus: 'pending',
        hostName: 'Alex',
      ),
      TestWidget.votingReminderBanner => const VotingReminderBanner(
        hostName: 'Alex',
      ),
      TestWidget.eventNoticeBox => const EventNoticeBox(),
      TestWidget.gameProposalScreen => GameProposalScreen(
        //Firestore
        usecases: GameProposalUsecases(
          FirestoreGameProposalRepository(FirebaseFirestore.instance),
        ),
        eventId: 'testEvent', // Testwert
        userId: 'testUser', // Testwert
      ),
      TestWidget.gameSelectionScreen => const GameSelectionScreen(games: _games),
      TestWidget.gameTieScreen => const GameTieScreen(tiedGames: _games, hostName: 'Alex',
      ),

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