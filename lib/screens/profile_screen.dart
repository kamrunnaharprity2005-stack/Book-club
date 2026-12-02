import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/books.dart';
import '../models/book.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import 'favorites_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  File? profileImage;

  String userName = 'Book Lover';
  String userEmail = 'booklover@example.com';

  final ImagePicker picker =
  ImagePicker();

  bool notificationsEnabled = false;

  TimeOfDay reminderTime =
  const TimeOfDay(
    hour: 20,
    minute: 0,
  );

  // =====================================================
  // COLORS
  // =====================================================

  static const Color primaryBlue =
  Color(0xFF3F51B5);

  static const Color darkText =
  Color(0xFF1E1E1E);

  static const Color greyText =
  Color(0xFF757575);

  static const Color cardBg =
  Color(0xFFF8F6FA);

  static const Color background =
  Color(0xFFFDFBFF);

  static const Color iconPurple =
  Color(0xFF5E35B1);

  static const Color iconRed =
  Color(0xFFE53935);

  static const Color iconOrange =
  Color(0xFFFB8C00);

  static const Color iconGrey =
  Color(0xFF757575);

  @override
  void initState() {
    super.initState();

    loadSavedProfile();
    loadNotificationSettings();
  }

  // =====================================================
  // LOAD PROFILE
  // =====================================================

  Future<void> loadSavedProfile() async {
    final name =
    await StorageService.getName();

    final email =
    await StorageService.getEmail();

    final imagePath =
    await StorageService.getImagePath();

    if (!mounted) return;

    setState(() {
      userName = name;
      userEmail = email;

      if (imagePath != null &&
          imagePath.isNotEmpty &&
          File(imagePath).existsSync()) {
        profileImage =
            File(imagePath);
      }
    });
  }

  // =====================================================
  // SAVE PROFILE
  // =====================================================

  Future<void> saveProfile() async {
    await StorageService.saveName(
      userName,
    );

    await StorageService.saveEmail(
      userEmail,
    );

    if (profileImage != null) {
      await StorageService.saveImagePath(
        profileImage!.path,
      );
    }
  }

  // =====================================================
  // LOAD NOTIFICATION SETTINGS
  // =====================================================

  Future<void> loadNotificationSettings() async {
    final prefs =
    await SharedPreferences.getInstance();

    final enabled =
        prefs.getBool(
          'notifications_enabled',
        ) ??
            false;

    final hour =
        prefs.getInt(
          'notification_hour',
        ) ??
            20;

    final minute =
        prefs.getInt(
          'notification_minute',
        ) ??
            0;

    if (!mounted) return;

    setState(() {
      notificationsEnabled =
          enabled;

      reminderTime = TimeOfDay(
        hour: hour,
        minute: minute,
      );
    });
  }

  // =====================================================
  // SAVE NOTIFICATION SETTINGS
  // =====================================================

  Future<void>
  saveNotificationSettings() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool(
      'notifications_enabled',
      notificationsEnabled,
    );

    await prefs.setInt(
      'notification_hour',
      reminderTime.hour,
    );

    await prefs.setInt(
      'notification_minute',
      reminderTime.minute,
    );
  }

  // =====================================================
  // CHOOSE PROFILE IMAGE
  // =====================================================

  void chooseImage() {
    showModalBottomSheet(
      context: context,

      backgroundColor:
      Colors.white,

      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20,
            ),

            child: Column(
              mainAxisSize:
              MainAxisSize.min,

              children: [

                Container(
                  width: 40,
                  height: 4,

                  decoration:
                  BoxDecoration(
                    color:
                    Colors.grey.shade300,

                    borderRadius:
                    BorderRadius.circular(
                      10,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                const Text(
                  'Profile Photo',

                  style: TextStyle(
                    fontSize: 19,
                    fontWeight:
                    FontWeight.bold,
                    color: darkText,
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                _imageOption(
                  icon:
                  Icons.camera_alt_outlined,

                  title:
                  'Camera',

                  subtitle:
                  'Take a new photo',

                  onTap: () {
                    Navigator.pop(
                      context,
                    );

                    pickImage(
                      ImageSource.camera,
                    );
                  },
                ),

                _imageOption(
                  icon:
                  Icons.photo_library_outlined,

                  title:
                  'Gallery',

                  subtitle:
                  'Choose from your gallery',

                  onTap: () {
                    Navigator.pop(
                      context,
                    );

                    pickImage(
                      ImageSource.gallery,
                    );
                  },
                ),

                _imageOption(
                  icon:
                  Icons.delete_outline,

                  title:
                  'Remove Photo',

                  subtitle:
                  'Remove current profile photo',

                  iconColor:
                  Colors.redAccent,

                  onTap: () async {
                    Navigator.pop(
                      context,
                    );

                    setState(() {
                      profileImage =
                      null;
                    });

                    final prefs =
                    await SharedPreferences
                        .getInstance();

                    await prefs.remove(
                      StorageService
                          .imagePathKey,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // IMAGE OPTION
  // =====================================================

  Widget _imageOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = iconPurple,
  }) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(
        vertical: 3,
      ),

      leading: Container(
        width: 48,
        height: 48,

        decoration:
        BoxDecoration(
          color:
          iconColor.withOpacity(
            0.10,
          ),

          borderRadius:
          BorderRadius.circular(
            15,
          ),
        ),

        child: Icon(
          icon,
          color: iconColor,
        ),
      ),

      title: Text(
        title,

        style:
        const TextStyle(
          fontWeight:
          FontWeight.w600,
        ),
      ),

      subtitle:
      Text(subtitle),

      onTap: onTap,
    );
  }

  // =====================================================
  // PICK AND CROP IMAGE
  // =====================================================

  Future<void> pickImage(
      ImageSource source,
      ) async {
    final XFile? image =
    await picker.pickImage(
      source: source,
    );

    if (image == null) return;

    final CroppedFile?
    croppedImage =
    await ImageCropper().cropImage(
      sourcePath:
      image.path,

      aspectRatio:
      const CropAspectRatio(
        ratioX: 1,
        ratioY: 1,
      ),

      uiSettings: [
        AndroidUiSettings(
          toolbarTitle:
          'Adjust Photo',
          lockAspectRatio:
          true,
        ),

        IOSUiSettings(
          title:
          'Adjust Photo',
        ),
      ],
    );

    if (croppedImage == null) {
      return;
    }

    final File newImage =
    File(croppedImage.path);

    setState(() {
      profileImage =
          newImage;
    });

    await StorageService
        .saveImagePath(
      newImage.path,
    );
  }

  // =====================================================
  // EDIT PROFILE
  // =====================================================

  void editProfile() {
    final nameController =
    TextEditingController(
      text: userName,
    );

    final emailController =
    TextEditingController(
      text: userEmail,
    );

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor:
          Colors.white,

          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              25,
            ),
          ),

          title: const Text(
            'Edit Profile',

            style: TextStyle(
              color: darkText,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          content: Column(
            mainAxisSize:
            MainAxisSize.min,

            children: [

              TextField(
                controller:
                nameController,

                decoration:
                InputDecoration(
                  labelText:
                  'Name',

                  prefixIcon:
                  const Icon(
                    Icons
                        .person_outline,
                    color:
                    iconPurple,
                  ),

                  filled: true,

                  fillColor:
                  cardBg,

                  border:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      15,
                    ),

                    borderSide:
                    BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(
                height: 14,
              ),

              TextField(
                controller:
                emailController,

                keyboardType:
                TextInputType
                    .emailAddress,

                decoration:
                InputDecoration(
                  labelText:
                  'Email',

                  prefixIcon:
                  const Icon(
                    Icons
                        .email_outlined,
                    color:
                    iconPurple,
                  ),

                  filled: true,

                  fillColor:
                  cardBg,

                  border:
                  OutlineInputBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      15,
                    ),

                    borderSide:
                    BorderSide.none,
                  ),
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },

              child:
              const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),

            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                iconPurple,

                foregroundColor:
                Colors.white,

                elevation: 0,

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
              ),

              onPressed: () async {
                final newName =
                nameController
                    .text
                    .trim();

                final newEmail =
                emailController
                    .text
                    .trim();

                setState(() {
                  userName =
                  newName.isEmpty
                      ? 'Book Lover'
                      : newName;

                  userEmail =
                  newEmail.isEmpty
                      ? 'booklover@example.com'
                      : newEmail;
                });

                await saveProfile();

                if (!context.mounted) {
                  return;
                }

                Navigator.pop(
                  context,
                );

                ScaffoldMessenger
                    .of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Profile updated successfully ✓',
                    ),
                  ),
                );
              },

              child:
              const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // MY REVIEWS
  // =====================================================

  void showMyReviews() {

    // Collect ONLY user's reviews
    final List<Map<String, dynamic>>
    myReviews = [];

    for (final book in books) {
      for (final userReview
      in book.userReviews) {
        myReviews.add({
          'book': book,
          'review': userReview,
        });
      }
    }

    // Latest review first
    final List<Map<String, dynamic>>
    displayReviews =
    myReviews.reversed.toList();

    showDialog(
      context: context,

      builder: (dialogContext) {

        return Dialog(
          backgroundColor:
          Colors.white,

          insetPadding:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 24,
          ),

          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              25,
            ),
          ),

          child: SizedBox(
            width: double.infinity,

            // BIGGER SCREEN
            height:
            MediaQuery.of(context)
                .size
                .height *
                0.82,

            child: Padding(
              padding:
              const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                15,
              ),

              child: Column(
                children: [

                  // ==========================================
                  // HEADER
                  // ==========================================

                  Row(
                    children: [

                      Container(
                        width: 50,
                        height: 50,

                        decoration:
                        BoxDecoration(
                          color:
                          iconOrange
                              .withOpacity(
                            0.12,
                          ),

                          borderRadius:
                          BorderRadius
                              .circular(
                            15,
                          ),
                        ),

                        child:
                        const Icon(
                          Icons
                              .rate_review_rounded,

                          color:
                          iconOrange,

                          size: 27,
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            const Text(
                              'My Reviews',

                              style:
                              TextStyle(
                                fontSize: 21,
                                fontWeight:
                                FontWeight
                                    .bold,
                                color:
                                darkText,
                              ),
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(
                              displayReviews
                                  .isEmpty
                                  ? 'No reviews yet'
                                  : '${displayReviews.length} review${displayReviews.length == 1 ? '' : 's'} by you',

                              style:
                              const TextStyle(
                                fontSize: 13,
                                color:
                                greyText,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                          );
                        },

                        icon:
                        const Icon(
                          Icons
                              .close_rounded,
                          color:
                          Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  const Divider(),

                  const SizedBox(
                    height: 8,
                  ),

                  // ==========================================
                  // REVIEWS
                  // ==========================================

                  Expanded(
                    child:
                    displayReviews.isEmpty
                        ? _emptyReviews()
                        : ListView.builder(
                      physics:
                      const BouncingScrollPhysics(),

                      itemCount:
                      displayReviews.length,

                      itemBuilder:
                          (
                          context,
                          index,
                          ) {
                        final Book book =
                        displayReviews[index]
                        ['book']
                        as Book;

                        final UserReview
                        userReview =
                        displayReviews[index]
                        ['review']
                        as UserReview;

                        return _reviewBookCard(
                          book:
                          book,

                          userReview:
                          userReview,
                        );
                      },
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  // ==========================================
                  // CLOSE BUTTON
                  // ==========================================

                  SizedBox(
                    width: double.infinity,

                    child:
                    ElevatedButton(
                      style:
                      ElevatedButton
                          .styleFrom(
                        backgroundColor:
                        iconPurple,

                        foregroundColor:
                        Colors.white,

                        elevation: 0,

                        padding:
                        const EdgeInsets
                            .symmetric(
                          vertical: 14,
                        ),

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            14,
                          ),
                        ),
                      ),

                      onPressed: () {
                        Navigator.pop(
                          dialogContext,
                        );
                      },

                      child:
                      const Text(
                        'Close',

                        style:
                        TextStyle(
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // EMPTY REVIEWS
  // =====================================================

  Widget _emptyReviews() {
    return Center(
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [

          Container(
            width: 85,
            height: 85,

            decoration:
            BoxDecoration(
              color:
              iconOrange
                  .withOpacity(
                0.10,
              ),

              shape:
              BoxShape.circle,
            ),

            child:
            const Icon(
              Icons
                  .rate_review_outlined,

              size: 42,

              color:
              iconOrange,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          const Text(
            'No Reviews Yet',

            style:
            TextStyle(
              fontSize: 19,
              fontWeight:
              FontWeight.bold,
              color:
              darkText,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          const Text(
            'Start reading and share your thoughts!',

            textAlign:
            TextAlign.center,

            style:
            TextStyle(
              color:
              greyText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // MY REVIEW CARD
  // =====================================================

  Widget _reviewBookCard({
    required Book book,
    required UserReview userReview,
  }) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 14,
      ),

      padding:
      const EdgeInsets.all(14),

      decoration:
      BoxDecoration(
        color: cardBg,

        borderRadius:
        BorderRadius.circular(
          18,
        ),

        border: Border.all(
          color:
          Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          // ==========================================
          // BOOK INFORMATION
          // ==========================================

          Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // BOOK COVER
              ClipRRect(
                borderRadius:
                BorderRadius.circular(
                  10,
                ),

                child:
                Image.asset(
                  book.cover,

                  width: 55,
                  height: 75,

                  fit: BoxFit.cover,

                  errorBuilder:
                      (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return Container(
                      width: 55,
                      height: 75,

                      color:
                      const Color(
                        0xFFEDE7F6,
                      ),

                      child:
                      const Icon(
                        Icons
                            .menu_book_rounded,

                        color:
                        iconPurple,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              // TITLE + AUTHOR
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

                  children: [

                    Text(
                      book.title,

                      maxLines: 2,

                      overflow:
                      TextOverflow
                          .ellipsis,

                      style:
                      const TextStyle(
                        fontWeight:
                        FontWeight.bold,

                        fontSize: 16,

                        color:
                        darkText,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      book.author,

                      maxLines: 2,

                      overflow:
                      TextOverflow
                          .ellipsis,

                      style:
                      const TextStyle(
                        fontSize: 12,
                        color:
                        greyText,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    // USER RATING
                    Row(
                      children: [

                        ...List.generate(
                          5,
                              (index) {
                            return Icon(
                              index <
                                  userReview
                                      .rating
                                      .round()
                                  ? Icons.star
                                  : Icons
                                  .star_border,

                              color:
                              Colors.amber,

                              size: 19,
                            );
                          },
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Text(
                          '${userReview.rating.toStringAsFixed(1)}/5',

                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight
                                .bold,

                            fontSize: 12,

                            color:
                            darkText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 12,
          ),

          // ==========================================
          // YOUR REVIEW
          // ==========================================

          Container(
            width: double.infinity,

            padding:
            const EdgeInsets.all(
              12,
            ),

            decoration:
            BoxDecoration(
              color:
              Colors.white,

              borderRadius:
              BorderRadius.circular(
                13,
              ),
            ),

            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,

              children: [

                const Icon(
                  Icons
                      .format_quote_rounded,

                  size: 20,

                  color:
                  iconOrange,
                ),

                const SizedBox(
                  width: 7,
                ),

                Expanded(
                  child: Text(
                    userReview.review,

                    style:
                    const TextStyle(
                      fontSize: 13,

                      color:
                      darkText,

                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // PICK REMINDER TIME
  // =====================================================

  Future<void>
  pickReminderTime() async {
    final TimeOfDay?
    selectedTime =
    await showTimePicker(
      context: context,

      initialTime:
      reminderTime,

      helpText:
      'Select Daily Reminder Time',
    );

    if (selectedTime == null) {
      return;
    }

    setState(() {
      reminderTime =
          selectedTime;
    });

    await saveNotificationSettings();

    if (notificationsEnabled) {
      await NotificationService
          .scheduleDailyNotification(
        hour:
        reminderTime.hour,

        minute:
        reminderTime.minute,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Reminder set for ${reminderTime.format(context)}',
          ),
        ),
      );
    }
  }

  // =====================================================
  // NOTIFICATION ON/OFF
  // =====================================================

  Future<void>
  changeNotificationStatus(
      bool value,
      ) async {

    if (value) {

      await NotificationService
          .notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();

      setState(() {
        notificationsEnabled =
        true;
      });

      await saveNotificationSettings();

      await NotificationService
          .scheduleDailyNotification(
        hour:
        reminderTime.hour,

        minute:
        reminderTime.minute,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Daily reminder set for ${reminderTime.format(context)} 🔔',
          ),
        ),
      );

    } else {

      setState(() {
        notificationsEnabled =
        false;
      });

      await saveNotificationSettings();

      await NotificationService
          .cancelDailyNotification();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Daily notifications turned OFF',
          ),
        ),
      );
    }
  }

  // =====================================================
  // SETTINGS
  // =====================================================

  void openSettings() {
    showModalBottomSheet(
      context: context,

      backgroundColor:
      Colors.white,

      isScrollControlled:
      true,

      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (context) {
        return StatefulBuilder(
          builder:
              (
              context,
              setModalState,
              ) {
            return SafeArea(
              child: Padding(
                padding:
                const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  20,
                ),

                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,

                  children: [

                    Container(
                      width: 40,
                      height: 4,

                      decoration:
                      BoxDecoration(
                        color:
                        Colors.grey.shade300,

                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    const Row(
                      children: [

                        CircleAvatar(
                          radius: 24,

                          backgroundColor:
                          cardBg,

                          child:
                          Icon(
                            Icons
                                .settings_outlined,

                            color:
                            iconPurple,
                          ),
                        ),

                        SizedBox(
                          width: 14,
                        ),

                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              'Settings',

                              style:
                              TextStyle(
                                fontSize: 20,
                                fontWeight:
                                FontWeight
                                    .bold,
                                color:
                                darkText,
                              ),
                            ),

                            Text(
                              'Customize your reading experience',

                              style:
                              TextStyle(
                                color:
                                greyText,
                                fontSize:
                                12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    const Divider(),

                    // NOTIFICATIONS
                    SwitchListTile(
                      contentPadding:
                      EdgeInsets.zero,

                      secondary:
                      Container(
                        width: 45,
                        height: 45,

                        decoration:
                        BoxDecoration(
                          color:
                          cardBg,

                          borderRadius:
                          BorderRadius
                              .circular(
                            14,
                          ),
                        ),

                        child:
                        const Icon(
                          Icons
                              .notifications_none,

                          color:
                          iconPurple,
                        ),
                      ),

                      title:
                      const Text(
                        'Daily Notifications',

                        style:
                        TextStyle(
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),

                      subtitle:
                      Text(
                        notificationsEnabled
                            ? 'Your daily reminder is ON'
                            : 'Your daily reminder is OFF',
                      ),

                      value:
                      notificationsEnabled,

                      onChanged:
                          (value) async {
                        await changeNotificationStatus(
                          value,
                        );

                        setModalState(
                              () {},
                        );
                      },
                    ),

                    // REMINDER TIME
                    ListTile(
                      contentPadding:
                      EdgeInsets.zero,

                      leading:
                      Container(
                        width: 45,
                        height: 45,

                        decoration:
                        BoxDecoration(
                          color:
                          cardBg,

                          borderRadius:
                          BorderRadius
                              .circular(
                            14,
                          ),
                        ),

                        child:
                        const Icon(
                          Icons
                              .access_time_rounded,

                          color:
                          iconPurple,
                        ),
                      ),

                      title:
                      const Text(
                        'Reminder Time',

                        style:
                        TextStyle(
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),

                      subtitle:
                      Text(
                        reminderTime
                            .format(
                          context,
                        ),
                      ),

                      trailing:
                      const Icon(
                        Icons
                            .chevron_right_rounded,

                        color:
                        Colors.grey,
                      ),

                      onTap: () async {
                        Navigator.pop(
                          context,
                        );

                        await pickReminderTime();

                        if (mounted) {
                          openSettings();
                        }
                      },
                    ),

                    const Divider(),

                    // ABOUT
                    ListTile(
                      contentPadding:
                      EdgeInsets.zero,

                      leading:
                      Container(
                        width: 45,
                        height: 45,

                        decoration:
                        BoxDecoration(
                          color:
                          cardBg,

                          borderRadius:
                          BorderRadius
                              .circular(
                            14,
                          ),
                        ),

                        child:
                        const Icon(
                          Icons
                              .auto_stories_outlined,

                          color:
                          iconPurple,
                        ),
                      ),

                      title:
                      const Text(
                        'About Book Club',

                        style:
                        TextStyle(
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),

                      subtitle:
                      const Text(
                        'Discover • Read • Review',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =====================================================
  // PROFILE AVATAR
  // =====================================================

  Widget profileAvatar() {
    return GestureDetector(
      onTap:
      chooseImage,

      child: Stack(
        clipBehavior:
        Clip.none,

        children: [

          Container(
            width: 110,
            height: 110,

            decoration:
            const BoxDecoration(
              shape:
              BoxShape.circle,

              color:
              primaryBlue,
            ),

            child:
            profileImage != null
                ? ClipOval(
              child:
              Image.file(
                profileImage!,
                width: 110,
                height: 110,
                fit:
                BoxFit.cover,
              ),
            )
                : const Icon(
              Icons.person,
              size: 65,
              color:
              Colors.white,
            ),
          ),

          Positioned(
            right: -5,
            bottom: 5,

            child: Container(
              width: 35,
              height: 35,

              decoration:
              BoxDecoration(
                color:
                Colors.white,

                shape:
                BoxShape.circle,

                border:
                Border.all(
                  color:
                  Colors.grey.shade300,

                  width: 1.5,
                ),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black
                        .withOpacity(
                      0.1,
                    ),

                    blurRadius: 5,

                    offset:
                    const Offset(
                      0,
                      2,
                    ),
                  ),
                ],
              ),

              child:
              const Icon(
                Icons
                    .camera_alt_rounded,

                size: 18,

                color:
                primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      backgroundColor:
      background,

      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Container(
              padding:
              const EdgeInsets
                  .symmetric(
                vertical: 16,
                horizontal: 20,
              ),

              color:
              background,

              child:
              const Center(
                child:
                Text(
                  'My Profile',

                  style:
                  TextStyle(
                    fontSize: 22,
                    fontWeight:
                    FontWeight
                        .bold,
                    color:
                    darkText,
                  ),
                ),
              ),
            ),

            // CONTENT
            Expanded(
              child:
              SingleChildScrollView(
                physics:
                const BouncingScrollPhysics(),

                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 24,
                ),

                child: Column(
                  children: [

                    const SizedBox(
                      height: 10,
                    ),

                    profileAvatar(),

                    const SizedBox(
                      height: 18,
                    ),

                    Text(
                      userName,

                      style:
                      const TextStyle(
                        fontSize: 24,
                        fontWeight:
                        FontWeight
                            .bold,
                        color:
                        darkText,
                      ),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      userEmail,

                      style:
                      const TextStyle(
                        fontSize: 14,
                        color:
                        greyText,
                      ),
                    ),

                    const SizedBox(
                      height: 35,
                    ),

                    // EDIT PROFILE
                    _buildMenuItem(
                      icon: Icons
                          .person_outline_rounded,

                      iconColor:
                      primaryBlue,

                      title:
                      'Edit Profile',

                      onTap:
                      editProfile,
                    ),

                    // FAVORITES
                    _buildMenuItem(
                      icon: Icons
                          .favorite_border_rounded,

                      iconColor:
                      iconRed,

                      title:
                      'My Favorites',

                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder:
                                (context) =>
                            const FavoritesScreen(),
                          ),
                        );
                      },
                    ),

                    // MY REVIEWS
                    _buildMenuItem(
                      icon: Icons
                          .rate_review_outlined,

                      iconColor:
                      iconOrange,

                      title:
                      'My Reviews',

                      onTap:
                      showMyReviews,
                    ),

                    // SETTINGS
                    _buildMenuItem(
                      icon: Icons
                          .settings_outlined,

                      iconColor:
                      iconGrey,

                      title:
                      'Settings',

                      onTap:
                      openSettings,
                    ),

                    const SizedBox(
                      height: 30,
                    ),

                    // FOOTER
                    const Text(
                      'Book Club',

                      style:
                      TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight
                            .bold,
                        color:
                        darkText,
                      ),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    const Text(
                      'Discover • Read • Review',

                      style:
                      TextStyle(
                        fontSize: 14,
                        color:
                        greyText,
                      ),
                    ),

                    const SizedBox(
                      height: 40,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // MENU ITEM
  // =====================================================

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),

      decoration:
      BoxDecoration(
        color:
        cardBg,

        borderRadius:
        BorderRadius.circular(
          16,
        ),

        border:
        Border.all(
          color:
          Colors.grey.shade200,

          width: 1,
        ),
      ),

      child: Material(
        color:
        Colors.transparent,

        child: InkWell(
          borderRadius:
          BorderRadius.circular(
            16,
          ),

          onTap:
          onTap,

          child: Padding(
            padding:
            const EdgeInsets
                .symmetric(
              horizontal: 16,
              vertical: 16,
            ),

            child: Row(
              children: [

                Icon(
                  icon,
                  color:
                  iconColor,
                  size: 24,
                ),

                const SizedBox(
                  width: 16,
                ),

                Expanded(
                  child: Text(
                    title,

                    style:
                    const TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight
                          .w500,
                      color:
                      darkText,
                    ),
                  ),
                ),

                Icon(
                  Icons
                      .chevron_right_rounded,

                  color:
                  Colors.grey
                      .shade400,

                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}