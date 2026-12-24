// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) => "Add ${count}";

  static String m1(username) => "Block @${username}?";

  static String m2(text) => "You: ${text}";

  static String m3(name) => "Send ${name} a message, a voice note or a track.";

  static String m4(count) =>
      "${Intl.plural(count, one: '1 like', other: '${count} likes')}";

  static String m5(username) => "Type your username (${username}) to confirm";

  static String m6(duration) => "Video, ${duration}";

  static String m7(message) => "Error: ${message}";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 member', other: '${count} members')}";

  static String m9(max) => "Maximum ${max} files allowed.";

  static String m10(filterLabel) => "No posts in \"${filterLabel}\" yet";

  static String m11(query) => "No results for \"${query}\"";

  static String m12(query) => "No results for \"${query}\"";

  static String m13(time) => "Offline — saved ${time}";

  static String m14(n, total) => "${n} of ${total}";

  static String m15(platform) => "Play on ${platform}";

  static String m16(date) => "Last seen ${date}";

  static String m17(n) => "Last seen ${n}m ago";

  static String m18(time) => "Last seen today at ${time}";

  static String m19(time) => "Last seen yesterday at ${time}";

  static String m20(time) => "Recording, ${time}";

  static String m21(name) => "${name} follows you. Remove them too?";

  static String m22(name) => "Replying to ${name}";

  static String m23(name) =>
      "${name} wants to send you a message.\nThey can\'t see that you\'ve viewed this request.";

  static String m24(seconds) => "You can ask for another code in ${seconds}s";

  static String m25(count) => "${count} d ago";

  static String m26(count) => "${count} h ago";

  static String m27(count) => "${count} min ago";

  static String m28(platform) => "Sharing from ${platform}";

  static String m29(reason) => "Sign-in failed: ${reason}";

  static String m30(count) => "${count}d ago";

  static String m31(count) => "${count}h ago";

  static String m32(count) => "${count}m ago";

  static String m33(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m34(count) =>
      "${Intl.plural(count, one: '1 week ago', other: '${count} weeks ago')}";

  static String m35(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  static String m36(username) =>
      "Are you sure you want to unblock @${username}?";

  static String m37(name) => "Unfollow ${name}?";

  static String m38(username) => "@${username} has been blocked.";

  static String m39(minutes) => "Videos up to ${minutes} minutes";

  static String m40(platform) => "Watch on ${platform}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutUsContactEmail": MessageLookupByLibrary.simpleMessage(
      "magddevf@gmail.com",
    ),
    "aboutUsContactLabel": MessageLookupByLibrary.simpleMessage("Get in touch"),
    "aboutUsDescription": MessageLookupByLibrary.simpleMessage(
      "Riff is a music-first social platform built for musicians, producers, and passionate listeners. Share what you\'re playing, discover who\'s listening to the same tracks, connect with fellow artists, and grow your musical community — all in one place.",
    ),
    "aboutUsDeveloperBio": MessageLookupByLibrary.simpleMessage(
      "Magd is a passionate Flutter developer who built Riff from the ground up — from backend architecture to pixel-perfect UI. A music lover himself, he created Riff to solve a real problem: there\'s no great social space designed purely for the music community.",
    ),
    "aboutUsDeveloperName": MessageLookupByLibrary.simpleMessage("Magd"),
    "aboutUsDeveloperRole": MessageLookupByLibrary.simpleMessage(
      "Founder & Full-Stack Developer",
    ),
    "aboutUsDeveloperTitle": MessageLookupByLibrary.simpleMessage(
      "Meet the Developer",
    ),
    "aboutUsDrawer": MessageLookupByLibrary.simpleMessage("About Riff"),
    "aboutUsDrawerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Our story and the team",
    ),
    "aboutUsMadeWith": MessageLookupByLibrary.simpleMessage(
      "Made with ❤️ for the music community",
    ),
    "aboutUsMission": MessageLookupByLibrary.simpleMessage("Our Mission"),
    "aboutUsMissionBody": MessageLookupByLibrary.simpleMessage(
      "Music is universal, but finding your people isn\'t always easy. Riff exists to close that gap — giving every musician and music lover a space to express themselves, share their sound, and connect authentically.",
    ),
    "aboutUsTagline": MessageLookupByLibrary.simpleMessage(
      "Your Music. Your People.",
    ),
    "aboutUsTitle": MessageLookupByLibrary.simpleMessage("About Riff"),
    "aboutUsVersion": MessageLookupByLibrary.simpleMessage("Version"),
    "acceptBtn": MessageLookupByLibrary.simpleMessage("Accept"),
    "acceptedYourFollowRequest": MessageLookupByLibrary.simpleMessage(
      "accepted your follow request.",
    ),
    "accountIsPrivate": MessageLookupByLibrary.simpleMessage(
      "This account is private",
    ),
    "accountSettingsDrawer": MessageLookupByLibrary.simpleMessage(
      "Account Settings",
    ),
    "accountSettingsSub": MessageLookupByLibrary.simpleMessage(
      "Privacy, password & security",
    ),
    "accountSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Account Settings",
    ),
    "accountsFollowed": MessageLookupByLibrary.simpleMessage(
      "Accounts followed\nwill appear here.",
    ),
    "addAComment": MessageLookupByLibrary.simpleMessage("Add a comment…"),
    "addAProfilePhoto": MessageLookupByLibrary.simpleMessage(
      "Add a profile photo",
    ),
    "addCaptionToShare": MessageLookupByLibrary.simpleMessage(
      "Add a caption to your share…",
    ),
    "addGenresInstruments": MessageLookupByLibrary.simpleMessage(
      "Add genres & instruments to get discovered by other musicians.",
    ),
    "addMore": MessageLookupByLibrary.simpleMessage("Add more"),
    "addSelected": m0,
    "additionalDetails": MessageLookupByLibrary.simpleMessage(
      "Additional details (optional)",
    ),
    "allPhotos": MessageLookupByLibrary.simpleMessage("All"),
    "alreadyHaveAnAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "anyoneCanFollow": MessageLookupByLibrary.simpleMessage(
      "Anyone can follow you and see your posts",
    ),
    "appLanguage": MessageLookupByLibrary.simpleMessage("App Language"),
    "appSettingsTitle": MessageLookupByLibrary.simpleMessage("App Settings"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Riff"),
    "appearanceSection": MessageLookupByLibrary.simpleMessage("Appearance"),
    "appleSignInFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t sign in with Apple",
    ),
    "areYouSureDeleteComment": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this comment?",
    ),
    "attachMedia": MessageLookupByLibrary.simpleMessage("Attach Media"),
    "beFirstToPostInCategory": MessageLookupByLibrary.simpleMessage(
      "Be the first to post something in this category.",
    ),
    "beFirstToSaySomething": MessageLookupByLibrary.simpleMessage(
      "Be the first to say something!",
    ),
    "blockFailed": MessageLookupByLibrary.simpleMessage(
      "Could not block this account. Try again.",
    ),
    "blockLabel": MessageLookupByLibrary.simpleMessage("Block"),
    "blockUserBody": MessageLookupByLibrary.simpleMessage(
      "They won\'t be able to message you or see your posts. You can unblock them from the menu at any time.",
    ),
    "blockUserTitle": m1,
    "blockedUsersDrawer": MessageLookupByLibrary.simpleMessage("Blocked Users"),
    "bugReportSubmitted": MessageLookupByLibrary.simpleMessage(
      "Bug report submitted. Thank you!",
    ),
    "bugTitleLabel": MessageLookupByLibrary.simpleMessage("Title"),
    "bySigningUpAccepting": MessageLookupByLibrary.simpleMessage(
      "By signing up you are accepting our",
    ),
    "cameraCaptureFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t capture that. Please try again.",
    ),
    "cameraHint": MessageLookupByLibrary.simpleMessage(
      "Tap for a photo, hold to record",
    ),
    "cameraOffTitle": MessageLookupByLibrary.simpleMessage("Camera is off"),
    "cameraPermissionNeeded": MessageLookupByLibrary.simpleMessage(
      "Riff needs camera access to take photos and videos.",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "No camera is available on this device.",
    ),
    "cancelBtn": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelEditTooltip": MessageLookupByLibrary.simpleMessage("Cancel edit"),
    "cancelReplyTooltip": MessageLookupByLibrary.simpleMessage("Cancel reply"),
    "changePasswordBtn": MessageLookupByLibrary.simpleMessage(
      "Change Password",
    ),
    "changePasswordSub": MessageLookupByLibrary.simpleMessage(
      "Update your account password",
    ),
    "changePasswordTile": MessageLookupByLibrary.simpleMessage(
      "Change Password",
    ),
    "changePasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Change Password",
    ),
    "changePhoto": MessageLookupByLibrary.simpleMessage("Change photo"),
    "changeSelection": MessageLookupByLibrary.simpleMessage("Change"),
    "chatDayToday": MessageLookupByLibrary.simpleMessage("Today"),
    "chatDayYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
    "chatMessagesTitle": MessageLookupByLibrary.simpleMessage("Messages"),
    "chatPreviewYou": m2,
    "chatStartBody": m3,
    "chatStartTitle": MessageLookupByLibrary.simpleMessage(
      "Start with a sound",
    ),
    "chatTabChats": MessageLookupByLibrary.simpleMessage("Chats"),
    "chatTabRequests": MessageLookupByLibrary.simpleMessage("Requests"),
    "chatsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Search for someone to start chatting.",
    ),
    "chatsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No conversations yet",
    ),
    "checkConnectionTryAgain": MessageLookupByLibrary.simpleMessage(
      "Check your connection and try again.",
    ),
    "checkYourConnection": MessageLookupByLibrary.simpleMessage(
      "Check your connection, then pull down to refresh.",
    ),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage(
      "Choose from gallery",
    ),
    "chooseFromGalleryProfile": MessageLookupByLibrary.simpleMessage(
      "Choose from Gallery",
    ),
    "choosePhotos": MessageLookupByLibrary.simpleMessage("Choose Photos"),
    "chooseVideo": MessageLookupByLibrary.simpleMessage("Choose a video"),
    "clearFilter": MessageLookupByLibrary.simpleMessage("Clear"),
    "commentCannotBeEmpty": MessageLookupByLibrary.simpleMessage(
      "Comment cannot be empty",
    ),
    "commentDeleted": MessageLookupByLibrary.simpleMessage("Comment deleted"),
    "commentLikes": m4,
    "commentOptionsLabel": MessageLookupByLibrary.simpleMessage(
      "Comment options",
    ),
    "commentUnavailable": MessageLookupByLibrary.simpleMessage(
      "Comment was deleted or unavailable.",
    ),
    "commentUpdated": MessageLookupByLibrary.simpleMessage("Comment updated"),
    "commentWasOnPost": MessageLookupByLibrary.simpleMessage(
      "Post this comment was on",
    ),
    "commentedOnYourPost": MessageLookupByLibrary.simpleMessage(
      "commented on your post.",
    ),
    "commentsLabel": MessageLookupByLibrary.simpleMessage("Comments"),
    "completeYourProfile": MessageLookupByLibrary.simpleMessage(
      "Complete your profile to get discovered!",
    ),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "Confirm your new password",
    ),
    "confirmNewPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Re-enter your new password",
    ),
    "confirmNewPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Confirm New Password",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm Password"),
    "connectSpotifyBtn": MessageLookupByLibrary.simpleMessage(
      "Connect Spotify",
    ),
    "continueBtn": MessageLookupByLibrary.simpleMessage("Continue"),
    "continueWithApple": MessageLookupByLibrary.simpleMessage(
      "Continue with Apple",
    ),
    "continueWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Continue with Google",
    ),
    "conversationDeleted": MessageLookupByLibrary.simpleMessage(
      "Conversation deleted",
    ),
    "conversationsSectionLabel": MessageLookupByLibrary.simpleMessage(
      "Conversations",
    ),
    "couldNotDeleteConversation": MessageLookupByLibrary.simpleMessage(
      "Could not delete conversation.",
    ),
    "couldNotStartChat": MessageLookupByLibrary.simpleMessage(
      "Could not start this chat. Try again.",
    ),
    "couldNotStartConversation": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t start that conversation.",
    ),
    "createAnAccount": MessageLookupByLibrary.simpleMessage(
      "Create an account",
    ),
    "createAnAccountBtn": MessageLookupByLibrary.simpleMessage(
      "Create An Account",
    ),
    "createGroupBtn": MessageLookupByLibrary.simpleMessage("Create"),
    "criticalSeverity": MessageLookupByLibrary.simpleMessage("Critical"),
    "currentLanguageName": MessageLookupByLibrary.simpleMessage("English"),
    "currentPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Enter your current password",
    ),
    "currentPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Current Password",
    ),
    "darkMode": MessageLookupByLibrary.simpleMessage("Dark Mode"),
    "darkModeOff": MessageLookupByLibrary.simpleMessage("Off"),
    "darkModeOn": MessageLookupByLibrary.simpleMessage("On"),
    "declineBtn": MessageLookupByLibrary.simpleMessage("Decline"),
    "declined": MessageLookupByLibrary.simpleMessage("Declined"),
    "defineYourself": MessageLookupByLibrary.simpleMessage(
      "Define Yourself\nin Your Unique Way.",
    ),
    "deleteAccountButton": MessageLookupByLibrary.simpleMessage(
      "Delete my account",
    ),
    "deleteAccountCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "deleteAccountConfirmAction": MessageLookupByLibrary.simpleMessage(
      "Delete",
    ),
    "deleteAccountConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Your account and all of your content will be permanently deleted. This can\'t be undone.",
    ),
    "deleteAccountConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Delete your account?",
    ),
    "deleteAccountFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t delete your account. Please try again.",
    ),
    "deleteAccountHeadline": MessageLookupByLibrary.simpleMessage(
      "Permanently delete your Riff account",
    ),
    "deleteAccountMenuItem": MessageLookupByLibrary.simpleMessage(
      "Delete account",
    ),
    "deleteAccountPasswordLabel": MessageLookupByLibrary.simpleMessage(
      "Enter your password to confirm",
    ),
    "deleteAccountPasswordRequired": MessageLookupByLibrary.simpleMessage(
      "Enter your password",
    ),
    "deleteAccountRemovedContent": MessageLookupByLibrary.simpleMessage(
      "Your posts, reels, comments and likes",
    ),
    "deleteAccountRemovedIntro": MessageLookupByLibrary.simpleMessage(
      "This removes:",
    ),
    "deleteAccountRemovedMessages": MessageLookupByLibrary.simpleMessage(
      "Your messages and conversations",
    ),
    "deleteAccountRemovedProfile": MessageLookupByLibrary.simpleMessage(
      "Your profile — name, username, email, bio, photo, instruments and genres",
    ),
    "deleteAccountRemovedSocial": MessageLookupByLibrary.simpleMessage(
      "Your followers, the people you follow, and your blocked list",
    ),
    "deleteAccountSuccess": MessageLookupByLibrary.simpleMessage(
      "Your account has been deleted.",
    ),
    "deleteAccountTitle": MessageLookupByLibrary.simpleMessage(
      "Delete account",
    ),
    "deleteAccountUsernameLabel": m5,
    "deleteAccountUsernameMismatch": MessageLookupByLibrary.simpleMessage(
      "That doesn\'t match your username",
    ),
    "deleteAccountWarning": MessageLookupByLibrary.simpleMessage(
      "This can\'t be undone. Your account and everything in it is deleted straight away.",
    ),
    "deleteAccountWrongPassword": MessageLookupByLibrary.simpleMessage(
      "Incorrect password",
    ),
    "deleteBtn": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Delete Comment",
    ),
    "deleteConversationContent": MessageLookupByLibrary.simpleMessage(
      "This will permanently delete all messages for everyone in this chat.",
    ),
    "deleteConversationTitle": MessageLookupByLibrary.simpleMessage(
      "Delete conversation?",
    ),
    "deleteForEveryoneBtn": MessageLookupByLibrary.simpleMessage(
      "Delete for everyone",
    ),
    "deleteMessageOption": MessageLookupByLibrary.simpleMessage(
      "Delete message",
    ),
    "deletePostDialogContent": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this post? This action cannot be undone.",
    ),
    "deletePostDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Delete Post?",
    ),
    "deletePostOption": MessageLookupByLibrary.simpleMessage("Delete Post"),
    "describeBugInDetail": MessageLookupByLibrary.simpleMessage(
      "Describe the bug in detail...",
    ),
    "describeTheFeature": MessageLookupByLibrary.simpleMessage(
      "Describe the feature",
    ),
    "directMessagingBeingBuilt": MessageLookupByLibrary.simpleMessage(
      "Direct messaging is being built.\nCheck back in the next update.",
    ),
    "discardRecording": MessageLookupByLibrary.simpleMessage(
      "Discard recording",
    ),
    "disconnectSpotify": MessageLookupByLibrary.simpleMessage(
      "Disconnect Spotify",
    ),
    "doYouWantToExit": MessageLookupByLibrary.simpleMessage(
      "Do you want to exit the app?",
    ),
    "dontHaveAnAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "editCommentTitle": MessageLookupByLibrary.simpleMessage("Edit Comment"),
    "editGroupTitle": MessageLookupByLibrary.simpleMessage("Edit group"),
    "editLabel": MessageLookupByLibrary.simpleMessage("Edit"),
    "editMessageOption": MessageLookupByLibrary.simpleMessage("Edit message"),
    "editPostOption": MessageLookupByLibrary.simpleMessage("Edit Post"),
    "editProfileBtn": MessageLookupByLibrary.simpleMessage("Edit profile"),
    "editYourComment": MessageLookupByLibrary.simpleMessage(
      "Edit your comment...",
    ),
    "editYourProfile": MessageLookupByLibrary.simpleMessage(
      "Edit your profile info",
    ),
    "editingMessageTitle": MessageLookupByLibrary.simpleMessage(
      "Editing message",
    ),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid email address",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email"),
    "emailNotReceived": MessageLookupByLibrary.simpleMessage(
      "Didn\'t get the email?",
    ),
    "emailOrUsername": MessageLookupByLibrary.simpleMessage(
      "Email or Username",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage("Email is required"),
    "emailSettingsHint": MessageLookupByLibrary.simpleMessage(
      "Enter your email",
    ),
    "emailSettingsLabel": MessageLookupByLibrary.simpleMessage("Email Address"),
    "enterCodeSubtitle": MessageLookupByLibrary.simpleMessage(
      "Enter 6 digit code that you\'ve received on your email address.",
    ),
    "enterCodeTitle": MessageLookupByLibrary.simpleMessage("Enter code"),
    "enterConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "Re-enter your password",
    ),
    "enterEmailOrUsername": MessageLookupByLibrary.simpleMessage(
      "Enter email or username",
    ),
    "enterNewPassword": MessageLookupByLibrary.simpleMessage(
      "Enter your new password",
    ),
    "enterYourEmailAddress": MessageLookupByLibrary.simpleMessage(
      "Enter your email address",
    ),
    "enterYourFullName": MessageLookupByLibrary.simpleMessage(
      "Enter your full name",
    ),
    "enterYourPassword": MessageLookupByLibrary.simpleMessage(
      "Enter your password",
    ),
    "enterYourUserName": MessageLookupByLibrary.simpleMessage(
      "Enter your username",
    ),
    "exitAppTitle": MessageLookupByLibrary.simpleMessage("Exit App"),
    "exitBtn": MessageLookupByLibrary.simpleMessage("Exit"),
    "failedToCreatePost": MessageLookupByLibrary.simpleMessage(
      "Failed to create post.",
    ),
    "failedToDeleteComment": MessageLookupByLibrary.simpleMessage(
      "Failed to delete comment",
    ),
    "failedToDeletePost": MessageLookupByLibrary.simpleMessage(
      "Failed to delete post.",
    ),
    "failedToLikePost": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update your like. Try again.",
    ),
    "failedToLoad": MessageLookupByLibrary.simpleMessage("Failed to load"),
    "failedToLoadComments": MessageLookupByLibrary.simpleMessage(
      "Failed to load comments",
    ),
    "failedToLoadMorePosts": MessageLookupByLibrary.simpleMessage(
      "Failed to load more posts",
    ),
    "failedToSendComment": MessageLookupByLibrary.simpleMessage(
      "Failed to send comment",
    ),
    "failedToSharePost": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t share this post. Try again.",
    ),
    "failedToSubmit": MessageLookupByLibrary.simpleMessage(
      "Failed to submit. Please try again.",
    ),
    "failedToSubmitReport": MessageLookupByLibrary.simpleMessage(
      "Failed to submit report. Try again.",
    ),
    "failedToUpdateComment": MessageLookupByLibrary.simpleMessage(
      "Failed to update comment",
    ),
    "failedToUpdateGroup": MessageLookupByLibrary.simpleMessage(
      "Could not update the group.",
    ),
    "failedToUpdateLike": MessageLookupByLibrary.simpleMessage(
      "Failed to update like",
    ),
    "failedToUpdatePost": MessageLookupByLibrary.simpleMessage(
      "Failed to update post.",
    ),
    "failedToUpdatePrivacy": MessageLookupByLibrary.simpleMessage(
      "Failed to update privacy setting",
    ),
    "falseInformation": MessageLookupByLibrary.simpleMessage(
      "False information",
    ),
    "featureRequestSubmitted": MessageLookupByLibrary.simpleMessage(
      "Feature request submitted. Thank you!",
    ),
    "featureRequestTitle": MessageLookupByLibrary.simpleMessage(
      "Feature Request",
    ),
    "featureTitleHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Dark mode for comments",
    ),
    "featureTitleLabel": MessageLookupByLibrary.simpleMessage("Feature title"),
    "feedStartsHere": MessageLookupByLibrary.simpleMessage(
      "Your feed starts here",
    ),
    "feedTitle": MessageLookupByLibrary.simpleMessage("Feed"),
    "fileLabel": MessageLookupByLibrary.simpleMessage("File"),
    "findYourPeople": MessageLookupByLibrary.simpleMessage("Find your people"),
    "flaggedComment": MessageLookupByLibrary.simpleMessage("Flagged Comment"),
    "flaggedPost": MessageLookupByLibrary.simpleMessage("Flagged Post"),
    "flashAuto": MessageLookupByLibrary.simpleMessage("Flash automatic"),
    "flashOff": MessageLookupByLibrary.simpleMessage("Flash off"),
    "flashOn": MessageLookupByLibrary.simpleMessage("Flash on"),
    "followArtistsToFillFeed": MessageLookupByLibrary.simpleMessage(
      "Follow artists and musicians to fill your feed.",
    ),
    "followBtn": MessageLookupByLibrary.simpleMessage("Follow"),
    "followFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t update that follow. Try again.",
    ),
    "followMorePeople": MessageLookupByLibrary.simpleMessage(
      "Follow more people to grow\nyour discovery feed.",
    ),
    "followRequestFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t answer that request. Try again.",
    ),
    "followersLabel": MessageLookupByLibrary.simpleMessage("Followers"),
    "followersTitle": MessageLookupByLibrary.simpleMessage("Followers"),
    "followingLabel": MessageLookupByLibrary.simpleMessage("Following"),
    "followingStatus": MessageLookupByLibrary.simpleMessage("Following"),
    "followingTitle": MessageLookupByLibrary.simpleMessage("Following"),
    "forgotPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Enter your email for the verification process. We will send a 6-digit code to your email.",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Forgot Password",
    ),
    "forgotYourPassword": MessageLookupByLibrary.simpleMessage(
      "Forgot your Password?",
    ),
    "fullName": MessageLookupByLibrary.simpleMessage("Full Name"),
    "fullNameExample": MessageLookupByLibrary.simpleMessage("e.g. John Doe"),
    "fullNameRequired": MessageLookupByLibrary.simpleMessage(
      "Full name is required",
    ),
    "galleryItemUnavailable": MessageLookupByLibrary.simpleMessage(
      "That item couldn\'t be opened. Try another.",
    ),
    "galleryPermissionNeeded": MessageLookupByLibrary.simpleMessage(
      "Allow photo access to pick from your gallery",
    ),
    "galleryPhotoItem": MessageLookupByLibrary.simpleMessage("Photo"),
    "galleryVideoItem": m6,
    "gateBody": MessageLookupByLibrary.simpleMessage(
      "Riff keeps your account details, posts and messages so the app can work. We do not sell your personal data.",
    ),
    "gateCloseApp": MessageLookupByLibrary.simpleMessage("Close App"),
    "gateDecline": MessageLookupByLibrary.simpleMessage("Decline"),
    "gateDeclinedBody": MessageLookupByLibrary.simpleMessage(
      "You need to accept the Privacy Policy to use Riff.",
    ),
    "gateDeclinedTitle": MessageLookupByLibrary.simpleMessage(
      "Cannot Continue",
    ),
    "gateGoBack": MessageLookupByLibrary.simpleMessage("Go Back"),
    "gateRead": MessageLookupByLibrary.simpleMessage("Read the Privacy Policy"),
    "gateTitle": MessageLookupByLibrary.simpleMessage("Your privacy matters"),
    "genresFilter": MessageLookupByLibrary.simpleMessage("Genres"),
    "genresSection": MessageLookupByLibrary.simpleMessage("Genres"),
    "genresSettingsLabel": MessageLookupByLibrary.simpleMessage("Music Genres"),
    "genresSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tap to select the genres you love",
    ),
    "getStarted": MessageLookupByLibrary.simpleMessage("Get Started"),
    "gmailAlreadyLinked": MessageLookupByLibrary.simpleMessage(
      "This Gmail is already linked to an account. Logging you in...",
    ),
    "gmailAlreadyLinkedTitle": MessageLookupByLibrary.simpleMessage(
      "Account Found",
    ),
    "googleAccountEmailNote": MessageLookupByLibrary.simpleMessage(
      "Email cannot be changed for Google accounts",
    ),
    "googleSignInFailed": MessageLookupByLibrary.simpleMessage(
      "Google sign-in was cancelled or failed. Please try again.",
    ),
    "googleSignInNoToken": MessageLookupByLibrary.simpleMessage(
      "Google signed you in but didn\'t return a sign-in token. This is a configuration problem on our side, not something you did.",
    ),
    "gotItBtn": MessageLookupByLibrary.simpleMessage("Got it"),
    "groupAdminBadge": MessageLookupByLibrary.simpleMessage("Admin"),
    "groupCreateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not create the group.",
    ),
    "groupCreationError": m7,
    "groupDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Description (optional)",
    ),
    "groupDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "groupDetailsTitle": MessageLookupByLibrary.simpleMessage("Group Info"),
    "groupMemberCount": m8,
    "groupMemberRequired": MessageLookupByLibrary.simpleMessage(
      "Add at least one member",
    ),
    "groupMembersSection": MessageLookupByLibrary.simpleMessage("Members"),
    "groupNameHint": MessageLookupByLibrary.simpleMessage("Group name"),
    "groupNameRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a group name",
    ),
    "groupNoDescription": MessageLookupByLibrary.simpleMessage(
      "No description",
    ),
    "groupPhotoFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update the photo.",
    ),
    "groupStartBody": MessageLookupByLibrary.simpleMessage(
      "Say when, where, and who brings the cables.",
    ),
    "groupStartTitle": MessageLookupByLibrary.simpleMessage("The band is here"),
    "harassmentOrBullying": MessageLookupByLibrary.simpleMessage(
      "Harassment or bullying",
    ),
    "hateSpeechOrDiscrimination": MessageLookupByLibrary.simpleMessage(
      "Hate speech or discrimination",
    ),
    "helpFriendsRecogniseYou": MessageLookupByLibrary.simpleMessage(
      "Help your friends recognise you.\nYou can always change this later.",
    ),
    "helpUsFixIssues": MessageLookupByLibrary.simpleMessage(
      "Help us fix issues",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "highSeverity": MessageLookupByLibrary.simpleMessage("High"),
    "howWeHandleData": MessageLookupByLibrary.simpleMessage(
      "How we handle your data",
    ),
    "impersonation": MessageLookupByLibrary.simpleMessage("Impersonation"),
    "instrumentsFilter": MessageLookupByLibrary.simpleMessage("Instruments"),
    "instrumentsLabel": MessageLookupByLibrary.simpleMessage("Instruments"),
    "instrumentsSection": MessageLookupByLibrary.simpleMessage("Instruments"),
    "instrumentsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Tap to select the instruments you play",
    ),
    "intellectualPropertyViolation": MessageLookupByLibrary.simpleMessage(
      "Intellectual property violation",
    ),
    "itsGreatToSeeYouAgain": MessageLookupByLibrary.simpleMessage(
      "It\'s great to see you again!",
    ),
    "joinBtn": MessageLookupByLibrary.simpleMessage("Join"),
    "keepBtn": MessageLookupByLibrary.simpleMessage("Keep"),
    "languageSection": MessageLookupByLibrary.simpleMessage("Language"),
    "lastPlayed": MessageLookupByLibrary.simpleMessage(
      "Last played on Spotify",
    ),
    "letsCreateYourAccount": MessageLookupByLibrary.simpleMessage(
      "Let\'s create your account.",
    ),
    "likeBtn": MessageLookupByLibrary.simpleMessage("Like"),
    "likedYourComment": MessageLookupByLibrary.simpleMessage(
      "liked your comment.",
    ),
    "likedYourPost": MessageLookupByLibrary.simpleMessage("liked your post."),
    "limitedPhotosNotice": MessageLookupByLibrary.simpleMessage(
      "Riff can only see the photos you picked",
    ),
    "linkedToGoogleAccount": MessageLookupByLibrary.simpleMessage(
      "This account uses Google Sign-In. Please use \'Continue with Google\' to log in.",
    ),
    "listeningNow": MessageLookupByLibrary.simpleMessage(
      "Listening now on Spotify",
    ),
    "loadingPost": MessageLookupByLibrary.simpleMessage("Loading post…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutBody": MessageLookupByLibrary.simpleMessage(
      "You\'ll need to sign in again to see your messages.",
    ),
    "logOutTitle": MessageLookupByLibrary.simpleMessage("Log out?"),
    "loginBtn": MessageLookupByLibrary.simpleMessage("Login"),
    "loginLink": MessageLookupByLibrary.simpleMessage("Log in"),
    "loginTitle": MessageLookupByLibrary.simpleMessage(
      "Log in to your account",
    ),
    "lowSeverity": MessageLookupByLibrary.simpleMessage("Low"),
    "manageBlockedUsers": MessageLookupByLibrary.simpleMessage(
      "Manage who you have blocked",
    ),
    "markAllRead": MessageLookupByLibrary.simpleMessage("Mark all read"),
    "markAllReadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t mark notifications as read. Try again.",
    ),
    "maximumFilesAllowed": m9,
    "mediaLabel": MessageLookupByLibrary.simpleMessage("Media"),
    "mediumSeverity": MessageLookupByLibrary.simpleMessage("Medium"),
    "messageBtn": MessageLookupByLibrary.simpleMessage("Message"),
    "messageDeletedLabel": MessageLookupByLibrary.simpleMessage(
      "Message deleted",
    ),
    "messageDiscard": MessageLookupByLibrary.simpleMessage("Discard"),
    "messageEditFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the edit",
    ),
    "messageEditedLabel": MessageLookupByLibrary.simpleMessage("edited"),
    "messageFailed": MessageLookupByLibrary.simpleMessage("Not sent"),
    "messageFailedSheetTitle": MessageLookupByLibrary.simpleMessage(
      "This message wasn\'t sent",
    ),
    "messageHint": MessageLookupByLibrary.simpleMessage("Message…"),
    "messageNotSent": MessageLookupByLibrary.simpleMessage(
      "Message not sent — check your connection and try again.",
    ),
    "messageNotSentTapRetry": MessageLookupByLibrary.simpleMessage(
      "Not sent. Tap to retry",
    ),
    "messageRetrySend": MessageLookupByLibrary.simpleMessage("Retry"),
    "messageSending": MessageLookupByLibrary.simpleMessage("Sending…"),
    "messagesComingSoon": MessageLookupByLibrary.simpleMessage(
      "Messages coming soon",
    ),
    "microphoneNeeded": MessageLookupByLibrary.simpleMessage(
      "Riff needs microphone access to record a voice note.",
    ),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "newGroupTitle": MessageLookupByLibrary.simpleMessage("New Group"),
    "newPasswordHint": MessageLookupByLibrary.simpleMessage(
      "Enter your new password",
    ),
    "newPasswordLabel": MessageLookupByLibrary.simpleMessage("New Password"),
    "newPostTitle": MessageLookupByLibrary.simpleMessage("New post"),
    "noBlockedUsers": MessageLookupByLibrary.simpleMessage("No blocked users"),
    "noBlockedUsersBody": MessageLookupByLibrary.simpleMessage(
      "Users you block won\'t appear in your feed or searches.",
    ),
    "noCameraTitle": MessageLookupByLibrary.simpleMessage("No camera found"),
    "noCommentsYet": MessageLookupByLibrary.simpleMessage("No comments yet"),
    "noConnection": MessageLookupByLibrary.simpleMessage("No Connection"),
    "noConversationsYet": MessageLookupByLibrary.simpleMessage(
      "No conversations yet.\nSearch for someone to start chatting.",
    ),
    "noFollowersYet": MessageLookupByLibrary.simpleMessage("No followers yet"),
    "noGenresSelected": MessageLookupByLibrary.simpleMessage(
      "Select at least one genre",
    ),
    "noLikesYet": MessageLookupByLibrary.simpleMessage("No likes yet"),
    "noLikesYetSubtitle": MessageLookupByLibrary.simpleMessage(
      "When people like this post, they\'ll show up here.",
    ),
    "noMessageRequests": MessageLookupByLibrary.simpleMessage(
      "No message requests",
    ),
    "noNotificationsYet": MessageLookupByLibrary.simpleMessage(
      "No notifications yet",
    ),
    "noPostsInCategory": m10,
    "noPostsLoaded": MessageLookupByLibrary.simpleMessage("No posts loaded"),
    "noPostsYet": MessageLookupByLibrary.simpleMessage("No posts yet"),
    "noReelsBody": MessageLookupByLibrary.simpleMessage(
      "Post a video to get started!",
    ),
    "noReelsTitle": MessageLookupByLibrary.simpleMessage("No reels yet"),
    "noReelsYet": MessageLookupByLibrary.simpleMessage(
      "No reels yet.\nPost a video to get started!",
    ),
    "noResultsForQuery": m11,
    "noResultsForQueryShort": m12,
    "noSuggestionsYet": MessageLookupByLibrary.simpleMessage(
      "No suggestions yet",
    ),
    "noSuggestionsYetBody": MessageLookupByLibrary.simpleMessage(
      "You can find people from Search any time.",
    ),
    "notFollowingAnyone": MessageLookupByLibrary.simpleMessage(
      "Not following anyone",
    ),
    "noteFromRiff": MessageLookupByLibrary.simpleMessage("A note from Riff"),
    "nothingToDiscoverYet": MessageLookupByLibrary.simpleMessage(
      "Nothing to discover yet",
    ),
    "notificationSetUpBtn": MessageLookupByLibrary.simpleMessage("Set up"),
    "notificationsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Likes, comments and follows show up here.",
    ),
    "notificationsOffBody": MessageLookupByLibrary.simpleMessage(
      "Turn them on to hear about messages",
    ),
    "notificationsOffTitle": MessageLookupByLibrary.simpleMessage(
      "Notifications are off",
    ),
    "notificationsTitle": MessageLookupByLibrary.simpleMessage("Notifications"),
    "nudityOrSexual": MessageLookupByLibrary.simpleMessage(
      "Nudity or sexual content",
    ),
    "offlineActionUnavailable": MessageLookupByLibrary.simpleMessage(
      "You\'re offline — try again once you reconnect",
    ),
    "offlineBackOnline": MessageLookupByLibrary.simpleMessage("Back online"),
    "offlineBannerSubtitle": MessageLookupByLibrary.simpleMessage(
      "Showing saved content",
    ),
    "offlineBannerTitle": MessageLookupByLibrary.simpleMessage(
      "You\'re offline",
    ),
    "offlineCachedNotice": MessageLookupByLibrary.simpleMessage(
      "Offline — showing content saved earlier",
    ),
    "offlineCachedNoticeWithTime": m13,
    "offlineNothingSaved": MessageLookupByLibrary.simpleMessage(
      "You\'re offline and nothing was saved for this screen yet.",
    ),
    "offlineNothingSavedTitle": MessageLookupByLibrary.simpleMessage(
      "Nothing saved here",
    ),
    "offlineRetryWhenBack": MessageLookupByLibrary.simpleMessage(
      "This will work again once you\'re back online.",
    ),
    "offlineTryAgain": MessageLookupByLibrary.simpleMessage(
      "Try again once you reconnect.",
    ),
    "onlyApprovedFollowers": MessageLookupByLibrary.simpleMessage(
      "Only approved followers can see your posts",
    ),
    "onlyFollowersSeePosts": MessageLookupByLibrary.simpleMessage(
      "Only approved followers can see these posts",
    ),
    "openCameraLabel": MessageLookupByLibrary.simpleMessage("Open camera"),
    "openExternalLink": MessageLookupByLibrary.simpleMessage("Open link"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open settings"),
    "orDivider": MessageLookupByLibrary.simpleMessage("Or"),
    "originalMessageUnavailable": MessageLookupByLibrary.simpleMessage(
      "Original message unavailable",
    ),
    "otherReason": MessageLookupByLibrary.simpleMessage("Other"),
    "passwordChangedFailure": MessageLookupByLibrary.simpleMessage(
      "Failed to change password. Please try again.",
    ),
    "passwordChangedSuccess": MessageLookupByLibrary.simpleMessage(
      "Password changed successfully!",
    ),
    "passwordIsRequired": MessageLookupByLibrary.simpleMessage(
      "Password is required",
    ),
    "passwordLabel": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordMinLength": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 8 characters",
    ),
    "passwordReqLength": MessageLookupByLibrary.simpleMessage(
      "At least 8 characters",
    ),
    "passwordReqLowercase": MessageLookupByLibrary.simpleMessage(
      "One lowercase letter",
    ),
    "passwordReqNumber": MessageLookupByLibrary.simpleMessage("One number"),
    "passwordReqSpecial": MessageLookupByLibrary.simpleMessage(
      "One special character",
    ),
    "passwordReqUppercase": MessageLookupByLibrary.simpleMessage(
      "One uppercase letter",
    ),
    "passwordStrengthFair": MessageLookupByLibrary.simpleMessage("Fair"),
    "passwordStrengthGood": MessageLookupByLibrary.simpleMessage("Good"),
    "passwordStrengthStrong": MessageLookupByLibrary.simpleMessage("Strong"),
    "passwordStrengthWeak": MessageLookupByLibrary.simpleMessage("Weak"),
    "passwordUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Password updated successfully.\nPlease login to continue.",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "pauseRecording": MessageLookupByLibrary.simpleMessage("Pause recording"),
    "peopleSection": MessageLookupByLibrary.simpleMessage("People"),
    "photoCounter": m14,
    "photoMode": MessageLookupByLibrary.simpleMessage("Photo"),
    "photoUploadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t upload your photo. Try again.",
    ),
    "photoWontLoad": MessageLookupByLibrary.simpleMessage(
      "This photo won\'t load",
    ),
    "playOnPlatform": m15,
    "playbackSpeedTitle": MessageLookupByLibrary.simpleMessage(
      "Playback speed",
    ),
    "pleaseAddTitle": MessageLookupByLibrary.simpleMessage(
      "Please add a title",
    ),
    "pleaseConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "Please confirm your password",
    ),
    "pleaseDescribeBug": MessageLookupByLibrary.simpleMessage(
      "Please describe the bug",
    ),
    "pleaseDescribeFeature": MessageLookupByLibrary.simpleMessage(
      "Please describe your feature request",
    ),
    "pleaseDescribeFeatureHint": MessageLookupByLibrary.simpleMessage(
      "e.g. Dark mode for comments",
    ),
    "pleaseEnterContentBeforePosting": MessageLookupByLibrary.simpleMessage(
      "Please enter content before posting.",
    ),
    "pleaseEnterContentBeforeUpdating": MessageLookupByLibrary.simpleMessage(
      "Please enter content before updating.",
    ),
    "pleaseEnterPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter a password",
    ),
    "pleaseEnterValidEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email address",
    ),
    "pleaseSelectAReason": MessageLookupByLibrary.simpleMessage(
      "Please select a reason",
    ),
    "popularPosts": MessageLookupByLibrary.simpleMessage("Popular posts"),
    "postBtn": MessageLookupByLibrary.simpleMessage("Post"),
    "postCreatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Post created successfully!",
    ),
    "postDeletedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Post deleted successfully!",
    ),
    "postLabel": MessageLookupByLibrary.simpleMessage("Post"),
    "postLikesTitle": MessageLookupByLibrary.simpleMessage("Likes"),
    "postNotFoundDeleted": MessageLookupByLibrary.simpleMessage(
      "Post not found or was deleted.",
    ),
    "postOptionsLabel": MessageLookupByLibrary.simpleMessage("Post options"),
    "postScreenTitle": MessageLookupByLibrary.simpleMessage("Post"),
    "postTextCopied": MessageLookupByLibrary.simpleMessage("Post text copied"),
    "postUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "The original post may have been deleted by its author, or removed after a report or for going against our standards.",
    ),
    "postUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "Post unavailable",
    ),
    "postUpdatedSuccessfully": MessageLookupByLibrary.simpleMessage(
      "Post updated successfully!",
    ),
    "postsLabel": MessageLookupByLibrary.simpleMessage("Posts"),
    "postsSection": MessageLookupByLibrary.simpleMessage("Posts"),
    "ppSection10Body": MessageLookupByLibrary.simpleMessage(
      "We may update this Privacy Policy from time to time. When we make significant changes, we will notify you via in-app notification or email. Continued use of Riff after changes are posted constitutes your acceptance of the updated policy.\n\nLast updated: June 2026.",
    ),
    "ppSection10Title": MessageLookupByLibrary.simpleMessage(
      "10. Changes to This Policy",
    ),
    "ppSection11Body": MessageLookupByLibrary.simpleMessage(
      "If you have questions, concerns, or requests regarding this Privacy Policy or your personal data, please contact us at:\n\nEmail: magddevf@gmail.com\n",
    ),
    "ppSection11Title": MessageLookupByLibrary.simpleMessage("11. Contact Us"),
    "ppSection1Body": MessageLookupByLibrary.simpleMessage(
      "Welcome to Riff (\"we\", \"our\", or \"us\"). Riff is a music-focused social platform that lets you share your passion for music, connect with other musicians and fans, and communicate through direct and group messaging.\n\nThis Privacy Policy explains what information we collect, how we use it, and your rights regarding your data. By creating an account or using Riff, you agree to this policy.",
    ),
    "ppSection1Title": MessageLookupByLibrary.simpleMessage("1. Introduction"),
    "ppSection2Body": MessageLookupByLibrary.simpleMessage(
      "Account information — When you sign up, we collect your full name, username, email address, and password (stored as a one-way hash).\n\nProfile information — Profile picture, bio, and music preferences including instruments you play and genres you enjoy.\n\nContent you create — Posts, reels, comments, reactions, and any media you upload (photos, videos, audio recordings).\n\nMessages — Direct messages and group chat content are stored on our servers to deliver them to recipients and support message history.\n\nDevice & usage data — Device model, OS version, app version, IP address, and in-app activity (screens visited, features used) for diagnostics and improvement.",
    ),
    "ppSection2Title": MessageLookupByLibrary.simpleMessage(
      "2. Information We Collect",
    ),
    "ppSection3Body": MessageLookupByLibrary.simpleMessage(
      "• Provide and operate the Riff service, including account management, messaging, and social features.\n• Personalise your feed and music recommendations based on your stated preferences.\n• Send push notifications about new messages, interactions, and platform updates (you can manage these in Settings → Notifications).\n• Detect and prevent fraud, abuse, and policy violations.\n• Analyse usage patterns to improve app performance and develop new features.\n• Respond to your support requests and bug reports.",
    ),
    "ppSection3Title": MessageLookupByLibrary.simpleMessage(
      "3. How We Use Your Information",
    ),
    "ppSection4Body": MessageLookupByLibrary.simpleMessage(
      "We do not sell your personal data to third parties.\n\nService providers — We share data with trusted third-party providers that help us operate Riff, including:\n• Firebase Cloud Messaging (FCM) — to deliver push notifications.\n• Cloud hosting providers — to store and serve app data securely.\n\nLegal requirements — We may disclose information if required by law, subpoena, or to protect the rights and safety of our users or the public.\n\nBusiness transfers — In the event of a merger, acquisition, or asset sale, user data may be transferred as part of that transaction.",
    ),
    "ppSection4Title": MessageLookupByLibrary.simpleMessage(
      "4. How We Share Your Information",
    ),
    "ppSection5Body": MessageLookupByLibrary.simpleMessage(
      "We use industry-standard security measures including encrypted connections (HTTPS/TLS), hashed passwords, JWT-based authentication with refresh tokens, and access controls to protect your data.\n\nNo method of transmission over the internet is 100% secure. While we strive to protect your data, we cannot guarantee absolute security.",
    ),
    "ppSection5Title": MessageLookupByLibrary.simpleMessage("5. Data Security"),
    "ppSection6Body": MessageLookupByLibrary.simpleMessage(
      "Messages sent through Riff are stored on our servers to ensure reliable delivery and support chat history. We do not read the content of your messages except where required by law or to investigate abuse reports you submit.\n\nOnline presence (e.g. \"Online\" / \"Last seen\") is shared with users you have a conversation with. You may restrict this in Settings.",
    ),
    "ppSection6Title": MessageLookupByLibrary.simpleMessage(
      "6. Messaging & Real-Time Features",
    ),
    "ppSection7Body": MessageLookupByLibrary.simpleMessage(
      "Riff is not intended for users under the age of 13. We do not knowingly collect personal information from children under 13. If we become aware that a child under 13 has provided us with personal information, we will delete it immediately.",
    ),
    "ppSection7Title": MessageLookupByLibrary.simpleMessage(
      "7. Children\'s Privacy",
    ),
    "ppSection8Body": MessageLookupByLibrary.simpleMessage(
      "Access & correction — You can view and update your profile information at any time through Settings.\n\nAccount deletion — You can delete your account from Settings → Account. This permanently removes your profile, posts, and personal data within 30 days.\n\nNotifications — Manage push notification preferences in Settings → Notifications or through your device\'s system settings.",
    ),
    "ppSection8Title": MessageLookupByLibrary.simpleMessage(
      "8. Your Rights & Choices",
    ),
    "ppSection9Body": MessageLookupByLibrary.simpleMessage(
      "Riff uses local device storage (SharedPreferences) to securely store your authentication tokens and user preferences such as theme settings. This data is stored only on your device and is cleared when you log out.",
    ),
    "ppSection9Title": MessageLookupByLibrary.simpleMessage(
      "9. Cookies & Local Storage",
    ),
    "presenceLastSeenDate": m16,
    "presenceLastSeenJustNow": MessageLookupByLibrary.simpleMessage(
      "Last seen just now",
    ),
    "presenceLastSeenMinutes": m17,
    "presenceLastSeenTodayAt": m18,
    "presenceLastSeenYesterdayAt": m19,
    "presenceOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "privacyAppearance": MessageLookupByLibrary.simpleMessage(
      "Appearance & language",
    ),
    "privacyLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load this setting. Tap to try again.",
    ),
    "privacyPolicyConsentPrefix": MessageLookupByLibrary.simpleMessage(
      "I have read and agree to the ",
    ),
    "privacyPolicyDrawer": MessageLookupByLibrary.simpleMessage(
      "Privacy Policy",
    ),
    "privacyPolicyHeaderSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your privacy matters to us. Read how we collect, use, and protect your data.",
    ),
    "privacyPolicyHeaderTitle": MessageLookupByLibrary.simpleMessage(
      "Riff Privacy Policy",
    ),
    "privacyPolicyLinkText": MessageLookupByLibrary.simpleMessage(
      "Privacy Policy",
    ),
    "privacyPolicyRequiredSnackbar": MessageLookupByLibrary.simpleMessage(
      "Please read and accept the Privacy Policy to continue.",
    ),
    "privacyPolicyScreenTitle": MessageLookupByLibrary.simpleMessage(
      "Privacy Policy",
    ),
    "privacySection": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privateAccount": MessageLookupByLibrary.simpleMessage("Private Account"),
    "privateAccountDisclaimer": MessageLookupByLibrary.simpleMessage(
      "When your account is private, only people you approve can follow you and see your posts and reels.",
    ),
    "proceedToLogin": MessageLookupByLibrary.simpleMessage("Proceed to Login"),
    "profilePhotoUpdated": MessageLookupByLibrary.simpleMessage(
      "Profile photo updated",
    ),
    "profileSavedFailure": MessageLookupByLibrary.simpleMessage(
      "Failed to save profile. Please try again.",
    ),
    "profileSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "Profile updated successfully!",
    ),
    "profileSettingsDrawer": MessageLookupByLibrary.simpleMessage(
      "Profile Settings",
    ),
    "profileSettingsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Update your name, username, email, and music genres.",
    ),
    "profileSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Profile Settings",
    ),
    "profileSettingsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t open profile settings. Please try again.",
    ),
    "reactToMessageTitle": MessageLookupByLibrary.simpleMessage("React"),
    "recordVideo": MessageLookupByLibrary.simpleMessage("Record video"),
    "recordVoiceNote": MessageLookupByLibrary.simpleMessage(
      "Record a voice note",
    ),
    "recordingElapsed": m20,
    "recordingInProgress": MessageLookupByLibrary.simpleMessage("Recording…"),
    "recordingPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "reelWontPlay": MessageLookupByLibrary.simpleMessage(
      "This video won\'t play on your phone.",
    ),
    "reelsTitle": MessageLookupByLibrary.simpleMessage("Reels"),
    "releaseToStop": MessageLookupByLibrary.simpleMessage("Release to stop"),
    "removeBtn": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeFollowerBody": m21,
    "removeFollowerTitle": MessageLookupByLibrary.simpleMessage(
      "Remove Follower?",
    ),
    "removeMediaLabel": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeReactionOption": MessageLookupByLibrary.simpleMessage(
      "Remove my reaction",
    ),
    "replyMessageOption": MessageLookupByLibrary.simpleMessage("Reply"),
    "replyToYou": MessageLookupByLibrary.simpleMessage("You"),
    "replyingToLabel": m22,
    "reportABugDrawer": MessageLookupByLibrary.simpleMessage("Report a Bug"),
    "reportABugTitle": MessageLookupByLibrary.simpleMessage("Report a Bug"),
    "reportCommentTitle": MessageLookupByLibrary.simpleMessage(
      "Report Comment",
    ),
    "reportLabel": MessageLookupByLibrary.simpleMessage("Report"),
    "reportPostOption": MessageLookupByLibrary.simpleMessage("Report Post"),
    "reportPostTitle": MessageLookupByLibrary.simpleMessage("Report Post"),
    "reportSubmittedThankYou": MessageLookupByLibrary.simpleMessage(
      "Report submitted. Thank you.",
    ),
    "requestAFeatureDrawer": MessageLookupByLibrary.simpleMessage(
      "Request a Feature",
    ),
    "requestBtn": MessageLookupByLibrary.simpleMessage("Request"),
    "requestInfoMessage": m23,
    "requestedBtn": MessageLookupByLibrary.simpleMessage("Requested"),
    "requestedToFollowYou": MessageLookupByLibrary.simpleMessage(
      "requested to follow you.",
    ),
    "requestsEmptyBody": MessageLookupByLibrary.simpleMessage(
      "Messages from people you don\'t follow land here first.",
    ),
    "resendCode": MessageLookupByLibrary.simpleMessage("Resend code"),
    "resendCodeFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t send another code. Try again.",
    ),
    "resendCodeSent": MessageLookupByLibrary.simpleMessage(
      "We\'ve sent another code.",
    ),
    "resendCodeWait": m24,
    "resetPasswordBtn": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "resetPasswordSubtitle": MessageLookupByLibrary.simpleMessage(
      "Set the new password for your account so you can login and access all the features.",
    ),
    "resetPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Reset Password",
    ),
    "resetYourPassword": MessageLookupByLibrary.simpleMessage(
      "Reset your password",
    ),
    "resumeRecording": MessageLookupByLibrary.simpleMessage("Resume recording"),
    "retryBtn": MessageLookupByLibrary.simpleMessage("Retry"),
    "saveAndContinue": MessageLookupByLibrary.simpleMessage("Save & Continue"),
    "saveChangesBtn": MessageLookupByLibrary.simpleMessage("Save Changes"),
    "saveEditBtn": MessageLookupByLibrary.simpleMessage("Save"),
    "saveProfileBtn": MessageLookupByLibrary.simpleMessage("Save Changes"),
    "savedDaysAgo": m25,
    "savedHoursAgo": m26,
    "savedJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "savedMinutesAgo": m27,
    "savingBtn": MessageLookupByLibrary.simpleMessage("Saving…"),
    "searchConversationsHint": MessageLookupByLibrary.simpleMessage(
      "Search people and conversations…",
    ),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Search people or posts…",
    ),
    "searchHintFollow": MessageLookupByLibrary.simpleMessage("Search"),
    "searchTitle": MessageLookupByLibrary.simpleMessage("Search"),
    "searchTryAnotherName": MessageLookupByLibrary.simpleMessage(
      "Try a different name.",
    ),
    "searchUsersHint": MessageLookupByLibrary.simpleMessage("Search users…"),
    "seeLikes": MessageLookupByLibrary.simpleMessage("See who liked this"),
    "selectGenres": MessageLookupByLibrary.simpleMessage(
      "Select the genres you love.\nThis helps us find your people.",
    ),
    "selectGenresTitle": MessageLookupByLibrary.simpleMessage("Select Genres"),
    "selectInstruments": MessageLookupByLibrary.simpleMessage(
      "Select the instruments you play.\nPick as many as you like.",
    ),
    "sendCodeBtn": MessageLookupByLibrary.simpleMessage("Send Code"),
    "sendComment": MessageLookupByLibrary.simpleMessage("Send comment"),
    "sendMessage": MessageLookupByLibrary.simpleMessage("Send"),
    "sendUsAnEmail": MessageLookupByLibrary.simpleMessage("Send us an email"),
    "sendingFile": MessageLookupByLibrary.simpleMessage("Sending file…"),
    "sendingPhoto": MessageLookupByLibrary.simpleMessage("Sending photo…"),
    "sendingVideo": MessageLookupByLibrary.simpleMessage("Sending video…"),
    "sendingVoice": MessageLookupByLibrary.simpleMessage("Sending voice…"),
    "serverError": MessageLookupByLibrary.simpleMessage("Server Error"),
    "serverProblemTryAgain": MessageLookupByLibrary.simpleMessage(
      "Riff had a problem loading this. Try again.",
    ),
    "settingsDrawer": MessageLookupByLibrary.simpleMessage("App Settings"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Settings"),
    "severityLabel": MessageLookupByLibrary.simpleMessage("Severity"),
    "shareBtn": MessageLookupByLibrary.simpleMessage("Share"),
    "shareSong": MessageLookupByLibrary.simpleMessage("Share song"),
    "shareYourIdeaWithRiff": MessageLookupByLibrary.simpleMessage(
      "Share your idea with the Riff team",
    ),
    "shareYourIdeas": MessageLookupByLibrary.simpleMessage("Share your ideas"),
    "shareYourMusicRiff": MessageLookupByLibrary.simpleMessage(
      "Share your latest music riff, thoughts, or gear...",
    ),
    "shareYourSound": MessageLookupByLibrary.simpleMessage(
      "Share your sound. Find your people.",
    ),
    "sharedAPost": MessageLookupByLibrary.simpleMessage("Shared a post"),
    "sharedPost": MessageLookupByLibrary.simpleMessage("Shared post"),
    "sharedYourPost": MessageLookupByLibrary.simpleMessage("shared your post."),
    "sharingFromPlatform": m28,
    "shortSummaryOfBug": MessageLookupByLibrary.simpleMessage(
      "Short summary of the bug",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "signInFailedWithReason": m29,
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "skipBtn": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipForNow": MessageLookupByLibrary.simpleMessage("Skip for now"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong",
    ),
    "spamOrMisleading": MessageLookupByLibrary.simpleMessage(
      "Spam or misleading",
    ),
    "sponsored": MessageLookupByLibrary.simpleMessage("Sponsored"),
    "spotifyApprove": MessageLookupByLibrary.simpleMessage(
      "Approve access in the browser",
    ),
    "spotifyConnectFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to Spotify",
    ),
    "spotifyConnectRetry": MessageLookupByLibrary.simpleMessage("Try again"),
    "spotifyConnectUnavailable": MessageLookupByLibrary.simpleMessage(
      "Spotify isn\'t available in this version of Riff.",
    ),
    "spotifyConnected": MessageLookupByLibrary.simpleMessage(
      "Connected to Spotify",
    ),
    "spotifyConnectedNotShared": MessageLookupByLibrary.simpleMessage(
      "Connected to Spotify, but we couldn\'t tell Riff — others won\'t see your track yet.",
    ),
    "spotifyConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting to Spotify",
    ),
    "spotifyNothingPlaying": MessageLookupByLibrary.simpleMessage(
      "Nothing playing",
    ),
    "spotifyPromptBody": MessageLookupByLibrary.simpleMessage(
      "Followers see it live",
    ),
    "spotifyPromptTitle": MessageLookupByLibrary.simpleMessage(
      "Show what you\'re playing",
    ),
    "startedFollowingYou": MessageLookupByLibrary.simpleMessage(
      "started following you.",
    ),
    "statusDelivered": MessageLookupByLibrary.simpleMessage("Delivered"),
    "statusRead": MessageLookupByLibrary.simpleMessage("Read"),
    "statusSent": MessageLookupByLibrary.simpleMessage("Sent"),
    "step1Of2": MessageLookupByLibrary.simpleMessage("Step 1 of 2"),
    "step2Of2": MessageLookupByLibrary.simpleMessage("Step 2 of 2"),
    "stepsHint": MessageLookupByLibrary.simpleMessage(
      "1. Open app\n2. Tap on...",
    ),
    "stepsToReproduce": MessageLookupByLibrary.simpleMessage(
      "Steps to reproduce (optional)",
    ),
    "stopRecording": MessageLookupByLibrary.simpleMessage("Stop recording"),
    "submitBugReportBtn": MessageLookupByLibrary.simpleMessage(
      "Submit Bug Report",
    ),
    "submitReportBtn": MessageLookupByLibrary.simpleMessage("Submit Report"),
    "submitRequestBtn": MessageLookupByLibrary.simpleMessage("Submit Request"),
    "successTitle": MessageLookupByLibrary.simpleMessage("Success!"),
    "switchCamera": MessageLookupByLibrary.simpleMessage("Switch camera"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabPost": MessageLookupByLibrary.simpleMessage("New post"),
    "tabProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "takeAPhoto": MessageLookupByLibrary.simpleMessage("Take a Photo"),
    "takePhoto": MessageLookupByLibrary.simpleMessage("Take photo"),
    "takePhotoOrVideo": MessageLookupByLibrary.simpleMessage(
      "Take photo or video",
    ),
    "tapToAddPhotosOrVideos": MessageLookupByLibrary.simpleMessage(
      "Tap to add photos or videos",
    ),
    "tapToSeeWhy": MessageLookupByLibrary.simpleMessage("Tap to see why"),
    "tellUsMoreAboutIssue": MessageLookupByLibrary.simpleMessage(
      "Tell us more about the issue...",
    ),
    "termsAndConditions": MessageLookupByLibrary.simpleMessage(
      "Terms and conditions.",
    ),
    "thisFieldIsRequired": MessageLookupByLibrary.simpleMessage(
      "This field is required",
    ),
    "timeDaysAgo": m30,
    "timeHoursAgo": m31,
    "timeJustNow": MessageLookupByLibrary.simpleMessage("just now"),
    "timeMinutesAgo": m32,
    "timeMonthsAgo": m33,
    "timeWeeksAgo": m34,
    "timeYearsAgo": m35,
    "trendingLabel": MessageLookupByLibrary.simpleMessage("Trending"),
    "tryAgainBtn": MessageLookupByLibrary.simpleMessage("Try Again"),
    "tryDifferentName": MessageLookupByLibrary.simpleMessage(
      "Try a different name\nor search term.",
    ),
    "unblockBody": m36,
    "unblockBtn": MessageLookupByLibrary.simpleMessage("Unblock"),
    "unblockFailed": MessageLookupByLibrary.simpleMessage(
      "Could not unblock this account. Try again.",
    ),
    "unblockTitle": MessageLookupByLibrary.simpleMessage("Unblock user?"),
    "unfollowBtn": MessageLookupByLibrary.simpleMessage("Unfollow"),
    "unfollowConfirmBody": MessageLookupByLibrary.simpleMessage(
      "You can follow them again any time.",
    ),
    "unfollowConfirmTitle": m37,
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unlike": MessageLookupByLibrary.simpleMessage("Unlike"),
    "updateBtn": MessageLookupByLibrary.simpleMessage("Update"),
    "userBlocked": m38,
    "userName": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameAvailable": MessageLookupByLibrary.simpleMessage(
      "Username is available",
    ),
    "usernameChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "usernameEnglishOnly": MessageLookupByLibrary.simpleMessage(
      "Username must contain only English letters, numbers, underscores or dots",
    ),
    "usernameHint": MessageLookupByLibrary.simpleMessage("e.g. john_doe"),
    "usernameLabel": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameRequired": MessageLookupByLibrary.simpleMessage(
      "Username is required",
    ),
    "usernameTaken": MessageLookupByLibrary.simpleMessage(
      "Username is already taken",
    ),
    "usernameUnchanged": MessageLookupByLibrary.simpleMessage(
      "This is your current username",
    ),
    "videoLabel": MessageLookupByLibrary.simpleMessage("Video"),
    "videoMode": MessageLookupByLibrary.simpleMessage("Video"),
    "videoTooLarge": MessageLookupByLibrary.simpleMessage(
      "That video is too large to upload. Please choose a shorter clip.",
    ),
    "videosUpToMinutes": m39,
    "viewPostLabel": MessageLookupByLibrary.simpleMessage("View post"),
    "viewsLabel": MessageLookupByLibrary.simpleMessage("Views"),
    "violenceOrDangerous": MessageLookupByLibrary.simpleMessage(
      "Violence or dangerous content",
    ),
    "voiceNoteLabel": MessageLookupByLibrary.simpleMessage("Voice note"),
    "voicePause": MessageLookupByLibrary.simpleMessage("Pause"),
    "voicePlay": MessageLookupByLibrary.simpleMessage("Play"),
    "voiceSpeed": MessageLookupByLibrary.simpleMessage("Playback speed"),
    "watchOnPlatform": m40,
    "whatDoYouListenTo": MessageLookupByLibrary.simpleMessage(
      "What do you listen to?",
    ),
    "whatDoYouPlay": MessageLookupByLibrary.simpleMessage("What do you play?"),
    "whatHappened": MessageLookupByLibrary.simpleMessage("What happened?"),
    "whatShouldItDo": MessageLookupByLibrary.simpleMessage(
      "What should it do? How should it work?",
    ),
    "whatsOnYourMind": MessageLookupByLibrary.simpleMessage(
      "What\'s on your mind?",
    ),
    "whenSomeonFollows": MessageLookupByLibrary.simpleMessage(
      "When someone follows this account,\nthey\'ll appear here.",
    ),
    "whoBenefitAndHow": MessageLookupByLibrary.simpleMessage(
      "Who would benefit and how?",
    ),
    "whyReportingAccount": MessageLookupByLibrary.simpleMessage(
      "Why are you reporting this account?",
    ),
    "whyReportingComment": MessageLookupByLibrary.simpleMessage(
      "Why are you reporting this comment?",
    ),
    "whyReportingPost": MessageLookupByLibrary.simpleMessage(
      "Why are you reporting this post?",
    ),
    "whyWouldBeUseful": MessageLookupByLibrary.simpleMessage(
      "Why would this be useful? (optional)",
    ),
    "writeCaption": MessageLookupByLibrary.simpleMessage(
      "Write a caption… (optional)",
    ),
    "wrongCurrentPassword": MessageLookupByLibrary.simpleMessage(
      "Current password is incorrect",
    ),
    "youLabel": MessageLookupByLibrary.simpleMessage("You"),
    "yourCaption": MessageLookupByLibrary.simpleMessage("Your caption"),
    "yourComment": MessageLookupByLibrary.simpleMessage("Your comment"),
    "yourCommentFlagged": MessageLookupByLibrary.simpleMessage(
      "Your comment was flagged",
    ),
    "yourMusicSocialFeed": MessageLookupByLibrary.simpleMessage(
      "Your music social feed",
    ),
    "yourPostFlagged": MessageLookupByLibrary.simpleMessage(
      "Your post was flagged",
    ),
    "yourReportIsAnonymous": MessageLookupByLibrary.simpleMessage(
      "Your report is anonymous. We review all reports carefully.",
    ),
  };
}
