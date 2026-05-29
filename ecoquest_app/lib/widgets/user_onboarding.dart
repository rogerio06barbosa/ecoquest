import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserOnboarding {
  static final UserOnboarding _instance = UserOnboarding._internal();
  factory UserOnboarding() => _instance;
  UserOnboarding._internal();

  final GlobalKey profileKey = GlobalKey();
  final GlobalKey statsKey = GlobalKey();
  final GlobalKey quizKey = GlobalKey();

  final GlobalKey ecoTasksKey = GlobalKey();
  final GlobalKey achievementsDashKey = GlobalKey();
  final GlobalKey leaderboardDashKey = GlobalKey();
  final GlobalKey friendsDashKey = GlobalKey();
  final GlobalKey weeklyActivityKey = GlobalKey();

  final GlobalKey firstTaskKey = GlobalKey();
  final GlobalKey achievementFirstCardKey = GlobalKey();
  final GlobalKey leaderboardSelectorKey = GlobalKey();
  final GlobalKey friendsAddButtonKey = GlobalKey();
  final GlobalKey friendsRequestsKey = GlobalKey();

  bool isTutorialActive = false;
  String? _currentUserId;
  final Set<String> _completedScreens = {};

  void checkAndShowDashboardTutorial(
      BuildContext context, bool hasSeenGuide, String userId) {
    if (!hasSeenGuide && !isTutorialActive && context.mounted) {
      isTutorialActive = true;
      _currentUserId = userId;
      _showDashboardTutorial(context);
    }
  }

  void forceRestartTutorial(BuildContext context, String userId) {
    isTutorialActive = true;
    _currentUserId = userId;
    _completedScreens.clear();
    _showDashboardTutorial(context);
  }

  void _showDashboardTutorial(BuildContext context) {
    TutorialCoachMark(
      targets: _getDashboardTargets(context),
      colorShadow: const Color(0xFF005088),
      hideSkip: true,
      paddingFocus: 10,
      opacityShadow: 0.9,
      onFinish: () => debugPrint("Primeira parte da Dashboard concluída!"),
      onSkip: () {
        _skipAllTutorials();
        return true;
      },
    ).show(context: context);
  }

  void resumeDashboardTutorial(BuildContext context) {
    if (!isTutorialActive) return;

    List<TargetFocus> targets = [];

    if (_completedScreens.contains('friends')) {
      targets = [
        _buildResumeTarget(
            identify: "tutorial_completed",
            key: profileKey,
            title: "All Set! 🎉",
            subtitle:
                "Congratulations! You've completed the onboarding tour. You're now ready to crush your eco-goals and compete with your friends.",
            buttonText: "Start Playing!",
            onButtonPressed: () {
              isTutorialActive = false;
              _saveGuideProgressToFirestore();
            })
      ];
    } else if (_completedScreens.contains('leaderboard') &&
        !_completedScreens.contains('friends')) {
      targets = [
        _buildResumeTarget(
          identify: "next_friends",
          key: friendsDashKey,
          title: "Connect with Friends!",
          subtitle:
              "Finally, let's open the Friends panel to finish your setup and prepare for challenges.",
          align: ContentAlign.top,
        )
      ];
    } else if (_completedScreens.contains('achievements') &&
        !_completedScreens.contains('leaderboard')) {
      targets = [
        _buildResumeTarget(
          identify: "next_leaderboard",
          key: leaderboardDashKey,
          title: "Check the Rankings!",
          subtitle:
              "You're doing great. Let's see where you stand globally on the Leaderboard.",
          align: ContentAlign.top,
        )
      ];
    } else if (_completedScreens.contains('eco_tasks') &&
        !_completedScreens.contains('achievements')) {
      targets = [
        _buildResumeTarget(
          identify: "next_achievements",
          key: achievementsDashKey,
          title: "Next Step: Achievements!",
          subtitle:
              "Awesome job completing your tasks! Now let's explore your unlocked rewards and achievements.",
          align: ContentAlign.top,
        )
      ];
    }

    if (targets.isNotEmpty) {
      TutorialCoachMark(
        targets: targets,
        colorShadow: const Color(0xFF005088),
        hideSkip: true,
        paddingFocus: 12,
        opacityShadow: 0.9,
      ).show(context: context);
    }
  }

  TargetFocus _buildResumeTarget({
    required String identify,
    required GlobalKey key,
    required String title,
    required String subtitle,
    String buttonText = "Got it!",
    VoidCallback? onButtonPressed,
    ContentAlign align = ContentAlign.bottom,
  }) {
    return TargetFocus(
      identify: identify,
      keyTarget: key,
      shape: ShapeLightFocus.RRect,
      contents: [
        TargetContent(
          align: align,
          builder: (context, controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF005088)),
                    onPressed: () {
                      controller.next();
                      if (onButtonPressed != null) onButtonPressed();
                    },
                    child: Text(buttonText),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  void continueEcoTasksTutorial(BuildContext context) {
    if (!isTutorialActive || _completedScreens.contains('eco_tasks')) return;
    _safeShowTutorial(
        context, 'eco_tasks', firstTaskKey, _getEcoTasksTargets());
  }

  void continueAchievementsTutorial(BuildContext context) {
    if (!isTutorialActive || _completedScreens.contains('achievements')) return;
    _safeShowTutorial(context, 'achievements', achievementFirstCardKey,
        _getAchievementsTargets());
  }

  void continueLeaderboardTutorial(BuildContext context) {
    if (!isTutorialActive || _completedScreens.contains('leaderboard')) return;
    _safeShowTutorial(context, 'leaderboard', leaderboardSelectorKey,
        _getLeaderboardTargets());
  }

  void continueFriendsTutorial(BuildContext context) {
    if (!isTutorialActive || _completedScreens.contains('friends')) return;
    _safeShowTutorial(
        context, 'friends', friendsAddButtonKey, _getFriendsTargets());
  }

  void _safeShowTutorial(BuildContext context, String screenKey,
      GlobalKey targetKey, List<TargetFocus> targets) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void trigger() {
        if (context.mounted && targetKey.currentContext != null) {
          _completedScreens.add(screenKey);
          _showScreenTutorial(context, targets);
        }
      }

      if (targetKey.currentContext != null) {
        trigger();
      } else {
        Future.delayed(const Duration(milliseconds: 350), () => trigger());
      }
    });
  }

  void _showScreenTutorial(BuildContext context, List<TargetFocus> targets) {
    TutorialCoachMark(
      targets: targets,
      colorShadow: const Color(0xFF005088),
      hideSkip: true,
      paddingFocus: 10,
      opacityShadow: 0.9,
      onFinish: () => debugPrint("Sub-screen tutorial finished"),
      onSkip: () {
        _skipAllTutorials();
        return true;
      },
    ).show(context: context);
  }

  Future<void> _saveGuideProgressToFirestore() async {
    if (_currentUserId != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUserId)
            .update({
          'has_seen_guide': true,
        });
        debugPrint("Progresso do Onboarding guardado com sucesso no Firebase!");
      } catch (e) {
        debugPrint("Error updating has_seen_guide: $e");
      }
    }
  }

  void _skipAllTutorials() {
    isTutorialActive = false;
    _completedScreens
        .addAll(['eco_tasks', 'achievements', 'leaderboard', 'friends']);
    _saveGuideProgressToFirestore();
  }

  Widget _buildTutorialControls(TutorialCoachMarkController controller,
      {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => controller.skip(),
            child: const Text("Skip Tutorial",
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF005088)),
            onPressed: () => controller.next(),
            child: Text(isLast ? "Got it!" : "Next Step"),
          ),
        ],
      ),
    );
  }

  List<TargetFocus> _getDashboardTargets(BuildContext context) {
    return [
      TargetFocus(
        identify: "profile",
        keyTarget: profileKey,
        alignSkip: Alignment.bottomRight,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Your Profile",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                    "Here you can customize your avatar and check your profile progress.",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                _buildTutorialControls(controller),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "stats",
        keyTarget: statsKey,
        shape: ShapeLightFocus.RRect,
        alignSkip: Alignment.bottomRight,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Your Performance",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                    "Monitor your active daily streak and accumulated experience points here.",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                _buildTutorialControls(controller),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "weekly_activity",
        keyTarget: weeklyActivityKey,
        shape: ShapeLightFocus.RRect,
        alignSkip: Alignment.bottomRight,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Weekly Activity",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                    "Track your daily consistency throughout the week. Complete your missions to keep the logs active!",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                _buildTutorialControls(controller),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "quiz",
        keyTarget: quizKey,
        shape: ShapeLightFocus.RRect,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Daily Eco Quiz",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                    "Answer eco-questions to validate knowledge and claim extra scores.",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                _buildTutorialControls(controller),
              ],
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "eco_tasks",
        keyTarget: ecoTasksKey,
        alignSkip: Alignment.topRight,
        shape: ShapeLightFocus.RRect,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Let's Get to Work!",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                    "Click on Daily Eco-Tasks to start your journey. The guide will continue dynamically!",
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                _buildTutorialControls(controller, isLast: true),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<TargetFocus> _getEcoTasksTargets() => [
        TargetFocus(
            identify: "first_eco_task",
            keyTarget: firstTaskKey,
            shape: ShapeLightFocus.RRect,
            contents: [
              TargetContent(
                  align: ContentAlign.bottom,
                  builder: (context, controller) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Your Daily Missions",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            const Text(
                                "Select tasks you've completed today to build your streak. Tap, then hit 'Claim Points'!",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                            _buildTutorialControls(controller, isLast: true)
                          ]))
            ])
      ];
  List<TargetFocus> _getAchievementsTargets() => [
        TargetFocus(
            identify: "first_achievement",
            keyTarget: achievementFirstCardKey,
            shape: ShapeLightFocus.RRect,
            contents: [
              TargetContent(
                  align: ContentAlign.bottom,
                  builder: (context, controller) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Your Trophies",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            const Text(
                                "Here you can see all your unlocked achievements and what you need to do to unlock the rest!",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                            _buildTutorialControls(controller, isLast: true)
                          ]))
            ])
      ];
  List<TargetFocus> _getLeaderboardTargets() => [
        TargetFocus(
            identify: "leaderboard_selector",
            keyTarget: leaderboardSelectorKey,
            shape: ShapeLightFocus.RRect,
            contents: [
              TargetContent(
                  align: ContentAlign.bottom,
                  builder: (context, controller) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Global vs Friends",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            const Text(
                                "Toggle here to see how you rank against the whole world, or just against your closest friends.",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                            _buildTutorialControls(controller, isLast: true)
                          ]))
            ])
      ];

  List<TargetFocus> _getFriendsTargets() {
    return [
      TargetFocus(
        identify: "friends_add",
        keyTarget: friendsAddButtonKey,
        shape: ShapeLightFocus.RRect,
        radius: 24,
        paddingFocus: 14,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) => SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Grow Your Network",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text(
                      "Tap here to search for other eco-warriors and send them a friend request.",
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  _buildTutorialControls(controller),
                ],
              ),
            ),
          ),
        ],
      ),
      TargetFocus(
        identify: "friends_requests",
        keyTarget: friendsRequestsKey,
        shape: ShapeLightFocus.Circle,
        paddingFocus: 12,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) => SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Check Your Inbox",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text(
                      "When someone adds you, their request will appear right here. Accept them to start competing together!",
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                  _buildTutorialControls(controller, isLast: true),
                ],
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
