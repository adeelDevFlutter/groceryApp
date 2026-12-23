// lib/core/localization/en_us.dart
const Map<String, String> enUs = {
  // ── APP ───────────────────────────────────────────────
  'app_name':           'Grocery App',
  'app_tagline':        'Fresh groceries delivered to your door',

  // ── HOME ──────────────────────────────────────────────
  'home':               'Home',
  'search_hint':        'Search fresh products...',
  // FIX (muse branch, search start rule): shown when a 1-2 letter
  // query finds nothing in the cache — Appwrite needs 3+ letters.
  'search_min_chars':   'Type at least 3 letters for more results',
  'popular_products':   'Popular Products',
  'all_products':       'All Products',
  'see_all':            'See All',
  'categories':         'Categories',
  'featured':           'Featured',
  'in_stock':           'In Stock',
  'out_of_stock':       '❌ Out of Stock',
  'no_products':        'No products found',
  
  "everyday_services": "Everyday Services",
  "gas_refill": "Gas Cylinder Refill",
  "gas_refill_subtitle": "Refill at your doorstep",
  "photocopy_printing": "Photocopy & Printing",
  "photocopy_printing_subtitle": "Upload & get it printed",
   'everyday_services_title': 'Everyday Services',
  'everyday_services_subtitle': 'Cylinder refill • Photocopy & Printing',
  // ── SERVICES ─────────────────────────────────────────────
'service_cylinder_title': 'Cylinder Refill',
'service_cylinder_subtitle': 'Order a refill',
'service_photocopy_title': 'Photocopy',
'service_photocopy_subtitle': 'Print your documents',
'service_order_now': 'Order now',

// ── CONTACT US ───────────────────────────────
'contact_us': 'Contact Us',
'contact_how_can_we_help': 'How can we help you?',
'contact_typically_reply': 'We typically reply within 24 hours',
'contact_from': 'From',
'contact_name': 'Name',
'contact_email': 'Email',
'contact_subject': 'Subject',
'contact_select_subject': 'Select a topic',
'contact_message': 'Message',
'contact_message_hint': 'Describe your issue or feedback...',
'contact_send': 'Send Message',
'contact_subject_order': 'Order Issue',
'contact_subject_payment': 'Payment Issue',
'contact_subject_delivery': 'Delivery Issue',
'delivery_note': 'Delivery Note',
'delivery_note_hint': 'Any specific instructions for delivery?',
'delivery_note_example': 'e.g., Bring some items, call on arrival, etc.',
'contact_subject_product': 'Product Quality',
'contact_subject_account': 'Account / Login',
'contact_subject_other': 'Other',
'contact_message_required': 'Please enter your message',
'contact_message_too_short': 'Message must be at least 10 characters',
'contact_message_sent': 'Your message has been sent. We\'ll reply soon.',
'contact_message_send_failed': 'Failed to send message. Try again.',
'fill_all_fields': 'Please fill all required fields',
'message_too_short': 'Message is too short',
'please_wait_before_sending': 'Please wait {s} seconds before sending again',
'login_required_to_contact': 'Please login to contact us',

// ── CYLINDER ORDER SHEET ───────────────────────────────
'cylinder': 'Cylinder',
'cylinder_title': 'Cylinder Refill',
'cylinder_subtitle': 'Rider picks up, refills & returns',
'cylinder_info_banner': 'Keep your cylinder ready. Our rider collects it, gets it refilled at the nearest station, and returns it to you.',
'cylinder_select_size': 'Select Cylinder Size',
'cylinder_add_button': 'Add Cylinder Refill',
'cylinder_added_cart': 'Cylinder refill added to cart',


// ── PHOTOCOPY ORDER SHEET ──────────────────────────────
'photocopy_title': 'Photocopy Service',
'photocopy_subtitle': 'Upload → We print → Rider delivers',
'photocopy_step_upload': 'Upload Your Document',
'photocopy_tap_to_upload': 'Tap to upload PDF or Image',
'photocopy_supported_formats': 'Supported: PDF, JPG, PNG',
'photocopy_copy_type': 'Copy Type',
'photocopy_pages': 'Pages to Copy',
'photocopy_copies': 'Number of Copies',
'photocopy_page_number': 'Page number:',
'photocopy_copy': 'copy',
'photocopy_upload_first': 'Upload doc first',
'photocopy_upload_failed_title': 'Upload Failed',
'photocopy_upload_failed_message': 'Could not upload document. Please try again.',
'photocopy_added_title': 'Photocopy Added',
'photocopy_added_message': 'copies added to cart',


  // ── PRODUCT ───────────────────────────────────────────
  'add_to_cart':        'Add to Cart',
  'added_to_cart':      'Added to Cart',
  'out_of_stock_msg':   'Out of Stock',
  // DISCOUNT (muse branch): badge text — use: '10' + 'discount_off'.tr
  // => "10% off". Urdu: "10% چھوٹ".
  'discount_off':       '% off',
  'related_products':   'Related Products',
  'description':        'Description',
  'unit':               'Unit',
  'stock':              'Stock',
  'price':              'Price',
  'quantity':           'Quantity',

  // ── FEATURED PRODUCTS VIEW ──────────────────────────────
'featured_badge': '⚡ Best Deals',
'featured_item': 'featured item',
'featured_items': 'featured items',
'no_featured_products': 'No featured products yet',
'no_featured_sub': 'Check back soon for deals!',

  // ── CART ──────────────────────────────────────────────
  'cart':               'Cart',
  'my_cart':            'My Cart',
  'cart_empty':         'Your cart is empty',
  'cart_empty_sub':     'Add items to get started',
  'subtotal':           'Subtotal',
  // DISCOUNT (muse branch): cart summary mein bachat wali row.
  'you_saved':          'You saved',
  'delivery':           'Delivery',
  'total':              'Total',
  'proceed_checkout':   'Proceed To Checkout',
  'remove':             'Remove',
  'increase':           'Increase',
  'decrease':           'Decrease',
  'login_to_view_cart': 'Login to view your cart',
  'login_to_view_cart_sub': 'Add items and checkout faster\nonce you\'re logged in',

  // ── CHECKOUT ──────────────────────────────────────────
  'delivery_details':   'Delivery Details',
  'delivery_address':   'Delivery Address',
  'address_hint':       'House No, Street No, Area, Bahawalpur...',
  'whatsapp_number':    'WhatsApp Number',
  'whatsapp_hint':      '03001234567 or +923001234567',
  'whatsapp_note':      'We will confirm your order on WhatsApp',
  'confirm_order':      'Confirm Order',
  'whatsapp_order':     'Order on WhatsApp',
  'order_placed_whatsapp_not_opened': 'Order placed, but WhatsApp could not open',
  'cancel':             'Cancel',
  'city_only':          'We deliver within Bahawalpur city only',
  'order_total':          'Order Total',
  'reorder': 'Reorder',
  'reorder_failed': 'Failed to reorder. Please try again.',
  'items_unavailable': 'Some items are unavailable. Please review your cart.',
  'reorder_not_found': 'not available anymore',
  'reorder_out_of_stock': 'out of stock',
  'reorder_only_available': 'only {count} available',
  'use_saved_address': 'Use saved address',


  // ── CART CHECKOUT ────────────────────────────────────────
'cannot_checkout': 'Cannot Checkout',
'out_of_stock_items': 'The following items',
'remove_before_proceeding': 'Remove before proceeding.',
'connect_to_internet': 'Connect to internet to place your order',
'order_placed_success': 'Your order has been placed successfully',
'enter_address_whatsapp': 'Enter your address & WhatsApp',
'valid_address_required': 'Please enter a valid delivery address (min 10 chars)',
'valid_whatsapp_required': 'Enter a valid WhatsApp number (11 or 13 digits)',

  // ── ORDERS ────────────────────────────────────────────
  'orders':             'My Orders',
  'order_id':           'Order ID',
  'no_orders':          'No Orders Yet',
  'no_orders_sub':      'Your orders will appear here',
  'start_shopping':     'Start Shopping',
  'order_placed':       'Order Placed!',
  'order_confirmed':    'Order Confirmed',
  'order_preparing':    'Preparing',
  'order_delivered':    'Delivered',
  'order_cancelled':    'Cancelled',
  'order_pending':      'Pending',
  'cancel_order':       'Cancel Order',
  'edit_order':         'Edit Order',
  'cancel_order_msg':   'Are you sure you want to cancel this order?',
  'cancel_failed':      'Order could not be cancelled. Please try again.',
  'order_cancelled_msg': 'Your order has been cancelled.',
  'keep_order':         'Keep Order',
  'edit_order_details': 'Edit Order Details',
  'update_address':     'Update address or WhatsApp',
  'save_changes':       'Save Changes',
  'order_note':         'Edit/cancel available until order is confirmed',

  // ── DELIVERY SLOT + ORDER TRACKING (muse branch, Dec 2026) ──
  'delivery_slot':       'Delivery Slot',
  'delivery_slot_asap_sub': 'We will deliver as soon as possible',
  'today':               'Today',
  'tomorrow':            'Tomorrow',
  'track_order':         'Track Order',
  'hide_tracking':       'Hide Tracking',
  'tracking_placed':     'Order Placed',
  'tracking_confirmed':  'Confirmed',
  'tracking_preparing':  'Preparing',
  'tracking_on_the_way': 'On the way',
  'tracking_delivered':  'Delivered',
  'tracking_cancelled':  'Order Cancelled',
  'tracking_now':        'Just now',
  'tracking_pending':    'Pending',

  // ── REVIEWS / RATINGS (muse branch, Dec 2026) ──────────────
  'reviews':             'Reviews',
  'reviews_count':       'reviews',
  'no_reviews_yet':      'No reviews yet',
  'no_reviews_sub':      'Be the first to share what you think about this product!',
  'write_review':        'Write a Review',
  'edit_review':         'Edit Your Review',
  'write_first_review':  'Write the First Review',
  'your_review':         'Your review',
  'review_very_bad':     'Very bad',
  'review_bad':          'Not good',
  'review_ok':           'Okay',
  'review_good':         'Good',
  'review_excellent':    'Excellent!',
  'review_comment_label': 'Your review',
  'review_comment_hint': 'How was the quality, freshness and packing?',
  'review_submit':       'Submit Review',
  'review_saved_title':  'Thank you!',
  'review_saved_msg':    'Your review has been published.',
  'review_updated_msg':  'Your review has been updated.',
  'review_save_failed':  'Review could not be saved right now — reviews are being set up. Please try again later.',
  'review_login_required': 'Please login to write a review.',

  // ── AUTH ──────────────────────────────────────────────
  'welcome_back':       'Welcome Back 👋',
  'login_sub':          'Login to continue shopping',
  'login':              'Login',
  'signup':             'Sign Up',
  'logout':             'Logout',
  'email':              'Email Address',
  'email_hint':         'Enter your email',
  'password':           'Password',
  'password_hint':      'Enter your password',
  'confirm_password':   'Confirm Password',
  'confirm_pass_hint':  'Re-enter your password',
  'forgot_password':    'Forgot Password?',
  'reset_password':     'Reset Password',
  'send_reset':         'Send Reset Link',
  'back_to_login':      'Back to Login',
  'no_account':         "Don't have an account?",
  'have_account':       'Already have an account?',
  'create_account':     'Create Account 🚀',
  'signup_sub':         'Sign up to start shopping',
  'full_name':          'Full Name',
  'name_hint':          'Enter your full name',
  'phone':              'Phone Number',
  'phone_hint':         '03001234567',
  'google_signin':      'Continue with Google',
  'guest_mode':         'Continue as Guest',
  'delete_account':     'Delete Account',
  'delete_account_msg': 'This will permanently delete your account.',
  'or': 'OR',
  'email_required': 'Please enter your email',
  'reset_link_sent': 'Reset link sent! Check your inbox and spam folder.',
  'reset_link_sent_sub': 'Check your email for the reset link',
  'reset_password_sub': 'Enter your email and we\'ll send a reset link',
  'password_hint_signup': 'Min 8 characters with letters & numbers',
  'confirm_password_required': 'Please confirm your password',
  'passwords_do_not_match': 'Passwords do not match',

  // ── CHANGE PASSWORD (Fix 18, muse branch) ──────────────────
  'change_password': 'Change Password',
  'change_password_guide': 'Your new password is set in both places at once — login and ordering. If your order is not going through, change your password here and try ordering again.',
  'change_password_new': 'New Password',
  'change_password_confirm': 'Confirm New Password',
  'change_password_hint_new': 'At least 8 characters',
  'change_password_required': 'Please enter a password',
  'change_password_min_length': 'Password must be at least 8 characters',
  'change_password_mismatch': 'Passwords do not match',
  'change_password_button': 'Change Password',
  'change_password_success': 'Password changed in both places. You can order now.',
  'change_password_partial': 'Login password changed, but the ordering password could not be changed. Please try again with your old password, or contact support.',
  'change_password_failed': 'Password could not be changed. Please try again.',
  'change_password_reauth_title': 'Please Confirm It’s You',
  'change_password_reauth_message': 'For security, please enter your current password once, then your new password will be set.',
  'change_password_old_title': 'Old Password Needed',
  'change_password_old_message': 'The ordering password could not be updated without your old password. Please enter your old password once.',
  'change_password_old_label': 'Old Password',
  'change_password_not_logged_in': 'Please log in first to change your password.',

  // ── PASSWORD RECOVERY (Fix 21, muse branch) ───────────────
  'recovery_email_sent_title': 'Check Your Email',
  'recovery_email_sent_message': 'Appwrite session could not be created. We sent a password reset email — open the mail and tap the link to reset your password (a page will open in your browser), then log in again.',
  'reset_password_title': 'Set a New Password',
  'reset_password_guide': 'Set a new password from the link in your email. It updates your ordering password at once, so your orders can go through again.',
  'reset_password_button': 'Set New Password',
  'reset_password_success': 'Your password has been reset. You can order now.',
  'reset_password_invalid': 'This reset link is invalid or has expired (links work for 1 hour). Please request a new email.',
  'reset_password_failed': 'Password could not be reset. Please try again.',
  'reset_password_resend': 'Send the email again',
  'reset_password_resent': 'Email sent again. Please check your inbox.',
  'reset_password_firebase_note': 'Your ordering password is updated, but your login password could not be updated this time. You can sync it later from Change Password.',

  // ── PROFILE ───────────────────────────────────────────
  'profile':            'Profile',
  'my_profile':         'My Profile',
  'edit':               'Edit',
  'save':               'Save',
  'no_changes':         'No Changes',
  'whatsapp_no':        'WhatsApp Number',
  'home_address':       'Home Address',
  'address_hint2':      'Your default delivery address',
  'unsaved_changes':    'You have unsaved changes',
  'modified':           'Modified',
  'email_readonly':     'Email cannot be changed',
  'personal_information': 'Personal Information',
'order_history': 'Order History',
'saved_addresses': 'Saved Addresses',
'notifications': 'Notifications',
'dark_mode': 'Dark Mode',
'profile_updated': 'Profile Updated Successfully',


'notifications_enabled':
    'Notifications have been enabled.',

'notifications_disabled':
    'Notifications have been disabled.',

'notification_permission_required':
    'Please allow notification permission to receive alerts.',

'notification_preference_failed':
    'Unable to update notification preference.',

'notification_settings_message':
    'Notifications are disabled. Please enable them from your device settings.',

'open_settings':
    'Open Settings',

// ── FAVOURITES ────────────────────────────────────────
'favourites': 'Favourites',
'no_favourites': 'No Favourites Yet',
'no_fav_sub': 'Tap the ❤️ on any product\nto save it here',
'clear_all': 'Clear All',
'clear_favourites_title': 'Clear Favourites?',
'clear_favourites_msg': 'All saved items will be removed from your favourites.',
'login_to_view_fav': 'Login to View Favourites',
'login_to_view_fav_sub': 'Save items you love and find\nthem here after logging in',
'browse_products': 'Browse Products',
'deal': '⚡ Deal',
'already_in_cart': '🛒 Already in Cart',
'already_in_cart_msg': 'is already in your cart',
'added': '✅ Added!',
'added_to_cart_msg': 'added to cart',
"currently_unavailable": "is currently unavailable",

  // ── NAVIGATION ────────────────────────────────────────
  'nav_home':           'Home',
  'nav_cart':           'Cart',
  'nav_favourites':     'Favourites',
  'nav_profile':        'Profile',

  // ── DRAWER ────────────────────────────────────────────
  'about_us':           'About Us',
  'terms':              'Terms & Conditions',
  'privacy':            'Privacy Policy',
  'help_support':    'Help & Support',
  'faqs':               'FAQs',
  'rate_app':           'Rate Our App',
  'login_signup':       'Login / Sign Up',

  // ── SEARCH ────────────────────────────────────────────
  'search':             'Search',
  'search_results':     'results for',
  'recent_searches':    'Recent Searches',
  'popular_searches':   'Popular Searches',
  'browse_categories':  'Browse Categories',
  'no_results':         'No products found',
  'try_different':      'Try a different keyword',
  'clear_search':       'Clear Search',
  'listening':          'Listening...',
  'speak_now':          'Speak your product name',
  'stop':               'Stop',
  'searching_all_products': 'Searching all products...',
'search_result_singular': 'result for',
'search_result_plural': 'results for',

  // ── NOTIFICATIONS ─────────────────────────────────────
  'back_online':        'Back online',
  'connection_restored':'Your connection has been restored',
  'no_internet':        'No internet connection',
  'cached_data':        'Showing cached data only',
  'reconnect':          'Please reconnect to continue',

  // ── COMMON ────────────────────────────────────────────
  'loading':            'Loading...',
  'retry':              'Retry',
  'ok':                 'OK',
  'yes':                'Yes',
  'no':                 'No',
  'error':              'Error',
  'success':            'Success',
  'rs':                 'Rs',
  'items':              'items',
  'item':               'item',
  'all':                'All',
  'clear':              'Clear',
  'close':              'Close',
  'confirm':            'Confirm',
  'submit':             'Submit',
  'back':               'Back',
  'language':           'Language',
  'english':            'English',
  'urdu':               'اردو',
  'loading_more_products':       'Loading more products...',
  'coming_soon': 'Coming Soon',
  'account': 'Account',
'preferences': 'Preferences',

  // ── RATE US ───────────────────────────────────────────
  'rate_us':            'Rate Our App',
  'rate_title':         'Enjoying Grocery App?',
  'rate_sub':           'Your feedback helps us improve.',
  'rate_question':      'How would you rate us?',
  'write_review':       'Write a Review (Optional)',
  'review_hint':        'Share your experience with us...',
  'submit_review':      'Submit Review',
  'maybe_later':        'Maybe Later',
  'thank_you':          'Thank You! 💚',
  'feedback_noted':     'Your feedback means the world to us.',

  // ── GUEST ─────────────────────────────────────────────
  'login_required':     'Login Required',
  'login_to_cart':      'add items to your cart',
  'login_to_fav':       'save items to favourites',
  'browsing_guest':     'Browsing as guest',

  // ── Greetings ─────────────────────────────────────
  'good_morning':        '🌅 Good Morning',
  'good_afternoon':      '☀️ Good Afternoon',
  'good_evening':        '🌇 Good Evening',
  'good_night':          '🌙 Good Night',
  'greeting_morning_message': 'Ready for fresh groceries?',
'greeting_afternoon_message': 'Time to restock your kitchen.',
'greeting_evening_message': "What's for dinner tonight?",
'greeting_night_message': "Plan tomorrow's grocery list with us.",


// ── DIALOGS ─────────────────────────────────────────────
// Exit Dialog
'exit_app_title': 'Exit App?',
'exit_app_message': 'Are you sure you want to exit\nthe app?',
'exit_app': 'Exit App',
'stay': 'Stay',

// Logout Dialog
'logout_title': 'Log Out?',
'logout_message': 'You\'ll need to sign in again\nto access your account.',

// Delete Account Dialog
'delete_account_title': 'Delete Account?',
'delete_account_message': 'This will permanently delete your account, all orders, and personal data.\n\nThis cannot be undone.',
'yes_delete_account': 'Yes, Delete My Account',
'are_you_sure_title': 'Are You Sure?',
'are_you_sure_message': 'Last chance — once deleted, your\naccount cannot be recovered.',
'delete_forever': 'Delete Forever',
'keep_account': 'Keep My Account',

// Login Required Dialog
'login_required_title': 'Login Required',
'login_required_message_start': 'You need to login to',
'login_required_message_end': '.\nJoin us — it\'s quick and free!',
'login_to_continue': 'Login to Continue',
'create_free_account': 'Create Free Account',

// ── CATEGORIES ─────────────────────────────────────────────
  "category_fruits":"Fruits",
  "category_vegetables":"Vegetables",
  "category_drinks":"Drinks",
  "category_edible_grocery":"Edible Grocery",
  "category_bakery":"Bakery",
  "category_dairy":"Dairy",
  "category_snacks":"Snacks",
  "category_meat":"Meat",
  "category_fresh":"Fresh",
  "category_baby":"Baby Care",
  "category_home":"Personal Care",
  "category_feminine":"Feminine Care",
  "category_frozen":"Frozen",
  'category_pet_essentials': 'Pet Essentials',
  'category_cosmetics': 'Cosmetics',
  'category_cylinder' : 'Cylinder Refill',
  'category_photocopy' : 'Photocopy',
  "filter_by_brand": "Filter by brand",
  "all_brands": "All brands",
  "filter_by_type": "Filter by type",
  "all_types": "All types",
  "more_from_brand": "More from this brand",
  "no_brands_available": "No brands available",
  "clear_filter": "Clear filter",

  // ── ALL CATEGORIES VIEW ─────────────────────────────────
'all_categories': 'All Categories',
'no_categories_title': 'No Categories Available',
'no_categories_sub': 'Check back later for new categories',
'categories_available': '{count} categories available',


  // ── ABOUT US ────────────────────────────────────────────
"who_we_are_title": "🌿 Who We Are",
'who_we_are_body': 'We are a passionate team dedicated to making grocery shopping effortless and affordable. Our app connects you directly to fresh, quality products delivered straight to your door — saving you time and effort every day.',
'our_mission_title': '🎯 Our Mission',
'our_mission_body': 'To make fresh groceries accessible to everyone — with fair prices, fast delivery, and a seamless shopping experience. We believe convenience and quality should go hand in hand.',
'why_choose_us_title': '⭐ Why Choose Us',
'fast_delivery_title': 'Fast Delivery',
'fast_delivery_sub': 'Your order at your door in the shortest time possible',
'fresh_products_title': 'Fresh Products',
'fresh_products_sub': 'Carefully selected fresh fruits, vegetables and more',
'best_prices_title': 'Best Prices',
'best_prices_sub': 'Competitive prices with regular deals and discounts',
'secure_payments_title': 'Secure Payments',
'secure_payments_sub': 'Your payment and personal data is always safe with us',
'easy_to_use_title': 'Easy to Use',
'easy_to_use_sub': 'Simple, clean app experience for everyone',
'contact_us_title': '📬 Contact Us',
'email_contact': 'Email',
'phone_contact': 'Phone',
'location_contact': 'Location',
'pakistan_location': 'Pakistan',
'version_text': 'Version 1.0.0 • © 2025 GroceryGhar',

// ── TERMS & CONDITIONS ──────────────────────────────────
'terms_title': 'Terms & Conditions',
'last_updated': 'Last updated: ',
'last_updated_date': 'July 1, 2026',

// Section 1
'terms_section_1_title': '1. Acceptance of Terms',
'terms_section_1_body': 'By downloading or using the GroceryGhar app, you agree to be bound by these Terms and Conditions. If you do not agree to these terms, please do not use our app.',

// Section 2
'terms_section_2_title': '2. Use of the App',
'terms_section_2_body': 'You must be at least 13 years old to use this app. You agree to provide accurate, current and complete information during registration and to update such information to keep it accurate and complete. You are responsible for maintaining the confidentiality of your account.',

// Section 3
'terms_section_3_title': '3. Orders & Delivery',
'terms_section_3_body': 'All orders are subject to product availability. We will notify you if a product is unavailable after you place your order. Delivery times are estimates and may vary based on your location and demand. We are not liable for delays caused by circumstances beyond our control.',

// Section 4
'terms_section_4_title': '4. Pricing & Payments',
'terms_section_4_body': 'All prices are displayed in PKR and are subject to change without notice. We reserve the right to refuse or cancel orders if pricing errors occur. Payments are processed securely through our payment partners.',

// Section 5
'terms_section_5_title': '5. Returns & Refunds',
'terms_section_5_body': 'If you receive a damaged or incorrect product, please contact us within 24 hours of delivery with photo evidence. Refunds are processed within 3–5 business days. Fresh produce returns are evaluated on a case-by-case basis.',

// Section 6
'terms_section_6_title': '6. User Conduct',
'terms_section_6_body': 'You agree not to misuse the app, submit false orders, impersonate others, or engage in any activity that disrupts our service. We reserve the right to suspend or terminate accounts that violate these terms.',

// Section 7
'terms_section_7_title': '7. Intellectual Property',
'terms_section_7_body': 'All content in this app including logos, text, graphics and software is the property of GroceryGhar and is protected by applicable intellectual property laws. You may not reproduce or distribute any content without our written permission.',

// Section 8
'terms_section_8_title': '8. Limitation of Liability',
'terms_section_8_body': 'GroceryGhar shall not be liable for any indirect, incidental, or consequential damages arising from your use of the app. Our total liability shall not exceed the amount you paid for the order in question.',

// Section 9
'terms_section_9_title': '9. Changes to Terms',
'terms_section_9_body': 'We reserve the right to modify these terms at any time. We will notify users of significant changes through the app. Continued use of the app after changes constitutes acceptance of the new terms.',

// Section 10
'terms_section_10_title': '10. Contact',
'terms_section_10_body': 'For questions about these Terms, contact us at:\ngroceryghar.team@gmail.com',


// ── PRIVACY POLICY ──────────────────────────────────────
'privacy_policy_title': 'Privacy Policy',


// Section 1
'privacy_section_1_title': '1. Information We Collect',
'privacy_section_1_body': 'We collect information you provide directly:\n\n• Name, email address and phone number at registration\n• Delivery address when placing orders\n• Order history and preferences\n• Device information and app usage data\n\nWe do not collect sensitive personal information such as financial details — payments are handled by secure third-party processors.',

// Section 2
'privacy_section_2_title': '2. How We Use Your Information',
'privacy_section_2_body': 'We use your information to:\n\n• Process and deliver your orders\n• Send order confirmations and updates\n• Improve our app and services\n• Send promotional offers (only with your consent)\n• Comply with legal obligations',

// Section 3
'privacy_section_3_title': '3. Data Sharing',
'privacy_section_3_body': 'We do not sell your personal data to third parties. We may share your information with:\n\n• Delivery partners (name and address only, for delivery)\n• Payment processors (for secure transactions)\n• Legal authorities (when required by law)',

// Section 4
'privacy_section_4_title': '4. Data Security',
'privacy_section_4_body': 'We implement industry-standard security measures to protect your data including encryption in transit and at rest. However, no method of transmission over the internet is 100% secure. We encourage you to use a strong password and keep it confidential.',

// Section 5
'privacy_section_5_title': '5. Data Retention',
'privacy_section_5_body': 'We retain your personal data as long as your account is active or as needed to provide services. You may request deletion of your account and associated data at any time by contacting us.',

// Section 6
'privacy_section_6_title': '6. Your Rights',
'privacy_section_6_body': 'You have the right to:\n\n• Access the personal data we hold about you\n• Request correction of inaccurate data\n• Request deletion of your data\n• Opt out of marketing communications\n\nTo exercise these rights, contact us at groceryghar.team@gmail.com',

// Section 7
'privacy_section_7_title': '7. Cookies & Analytics',
'privacy_section_7_body': 'Our app may use analytics tools to understand usage patterns and improve performance. This data is aggregated and does not identify individual users. You can opt out through your device settings.',

// Section 8
'privacy_section_8_title': '8. Children\'s Privacy',
'privacy_section_8_body': 'Our app is not intended for children under 13. We do not knowingly collect personal information from children. If you believe a child has provided us with their data, please contact us immediately.',

// Section 9
'privacy_section_9_title': '9. Changes to This Policy',
'privacy_section_9_body': 'We may update this Privacy Policy from time to time. We will notify you of significant changes through the app. Your continued use after changes constitutes acceptance of the updated policy.',

// Section 10
'privacy_section_10_title': '10. Contact Us',
'privacy_section_10_body': 'For privacy-related questions or requests:\n\nEmail: groceryghar.team@gmail.com\nPhone: +92 3331727772',


// ── HELP & SUPPORT ──────────────────────────────────────
'help_support_title': 'Help & Support',

// Hero Section
'help_hero_title': 'How can we\nhelp you? 👋',
'help_hero_subtitle': 'We\'re here for you 7 days\na week, anytime.',

// Contact Section
'help_contact_us': 'Contact Us',
'help_call_us': 'Call Us',
'help_whatsapp': 'WhatsApp',
'help_chat_with_us': 'Chat with us',
'help_email': 'Email',

// Quick Help
'help_quick_help': 'Quick Help',

// Order Issues
'help_order_issues_title': 'Order Issues',
'help_order_issues_subtitle': 'Wrong item, missing product, order not received',
'help_order_topic_1': 'If you received a wrong item, contact us within 24 hours with a photo.',
'help_order_topic_2': 'Missing items from your order will be refunded or re-delivered promptly.',
'help_order_topic_3': 'If your order hasn\'t arrived, check your order status in Order History.',

// Delivery
'help_delivery_title': 'Delivery',
'help_delivery_subtitle': 'Delivery time, areas, tracking',
'help_delivery_topic_1': 'We deliver to all major areas of Bahawalpur city.',
'help_delivery_topic_2': 'Standard delivery takes 1–3 hours depending on your location.',
'help_delivery_topic_3': 'Live order tracking is coming soon — check Order History for status updates.',

// Payments
'help_payments_title': 'Payments & Refunds',
'help_payments_subtitle': 'Payment methods, refund process',
'help_payments_topic_1': 'We currently accept Cash on Delivery (COD). Online payment coming soon.',
'help_payments_topic_2': 'Refunds for damaged or wrong items are processed within 3–5 business days.',
'help_payments_topic_3': 'Contact support within 24 hours of delivery for any payment issues.',

// Cancellations
'help_cancellations_title': 'Cancellations',
'help_cancellations_subtitle': 'How to cancel, cancellation policy',
'help_cancellations_topic_1': 'You can cancel your order before it is dispatched.',
'help_cancellations_topic_2': 'Once your order is dispatched, cancellation is not possible.',
'help_cancellations_topic_3': 'To cancel, go to Order History and tap on your active order.',

// Account
'help_account_title': 'Account & Profile',
'help_account_subtitle': 'Login issues, profile updates, password',
'help_account_topic_1': 'To update your profile, go to Profile tab and tap Edit.',
'help_account_topic_2': 'If you forgot your password, use the "Forgot Password" option on login.',
'help_account_topic_3': 'To delete your account, delete account form app drawer delete account option.',

// Support Hours
'help_support_hours': '🕐 Support Hours',
'help_monday_saturday': 'Monday – Saturday',
'help_monday_saturday_hours': '9:00 AM – 9:00 PM',
'help_sunday': 'Sunday',
'help_sunday_hours': '10:00 AM – 6:00 PM',
'help_app_ordering': 'App ordering is available 24/7',

// Email
'help_email_subject': 'Support Request',
'help_email_body': 'Hello GroceryGhar Team,',


// ── FAQS ──────────────────────────────────────────────────
'faqs_title': 'FAQs',
'faq_q_label': 'Q',

// FAQ Questions & Answers
'faq_q1': 'How do I place an order?',
'faq_a1': 'Browse products on the home screen, tap any product to view details, add it to your cart, then proceed to checkout. Enter your delivery address and confirm your order.',

'faq_q2': 'What areas do you deliver to?',
'faq_a2': 'We are currently delivering within selected areas. We are expanding rapidly — check the app for the latest delivery coverage in your area.',

'faq_q3': 'How long does delivery take?',
'faq_a3': 'Standard delivery typically takes 1–3 hours depending on your location and order volume. You will receive updates on your order status through the app.',

'faq_q4': 'What payment methods are accepted?',
'faq_a4': 'We currently accept Cash on Delivery (COD). Online payment options are coming soon.',

'faq_q5': 'Can I cancel or modify my order?',
'faq_a5': 'You can cancel your order before it is dispatched. Once dispatched, cancellation is not possible. To modify an order, please contact our support team as soon as possible.',

'faq_q6': 'What if I receive a wrong or damaged item?',
'faq_a6': 'We sincerely apologise for any inconvenience. Please contact us within 24 hours of delivery with a photo of the item. We will arrange a replacement or refund promptly.',

'faq_q7': 'Are the products fresh?',
'faq_a7': 'Yes. We source our products from trusted suppliers and conduct quality checks before dispatch. Freshness and quality are our top priority.',

'faq_q8': 'Is there a minimum order value?',
'faq_a8': 'Yes. The minimum order value is Rs. 1,000. This helps us maintain efficient delivery and ensure the best service for all customers.',

'faq_q9': 'How do I track my order?',
'faq_a9': 'You can view your order status in the Order History section of the app. We are working on live tracking — coming soon.',

'faq_q10': 'How do I contact customer support?',
'faq_a10': 'You can reach us via email at groceryGhar.team@gmail.com or call us at +92 333 1727772. We are available 7 days a week.',

'faq_q11': 'My order is not going through. What should I do?',
'faq_a11': 'Open the drawer and tap "Change Password". Set a new password — it updates both your login and ordering passwords at once. Then try placing your order again.',
'faq_q12': 'I signed in with Google and my order is not going through. What should I do?',
'faq_a12': 'When you signed in with Google, the app sent a password reset email to you. Open that email and tap the link — the app will open and you can set a new password. After that, try placing your order again.',


// ── RATE US ──────────────────────────────────────────────

'rate_tap_star': 'Tap a star to rate',
'rate_poor': 'Poor 😞',
'rate_fair': 'Fair 😐',
'rate_good': 'Good 🙂',
'rate_great': 'Great 😊',
'rate_excellent': 'Excellent! 🤩',
'rate_please_rate': 'Please Rate Us',
'rate_tap_star_message': 'Tap a star to give your rating',
'rate_write_review': 'Write a Review (Optional)',
'rate_review_hint': 'Share your experience with us...',
'rate_what_did_you_like': 'What did you like?',
'rate_submit_review': 'Submit Review',
'rate_maybe_later': 'Maybe Later',
'rate_submit_error': 'Failed to submit review. Please try again.',
'rate_thank_you': 'Thank You! 💚',
'rate_feedback_noted': 'Your feedback means the world to us.\nWe\'re always working to make\nGrocery App better for you!',
'rate_back_to_home': 'Back to Home',

// Rate Chips - Positive
'rate_chip_fast_delivery': '🚀 Fast Delivery',
'rate_chip_easy_to_use': '🛒 Easy to Use',
'rate_chip_fresh_products': '🥦 Fresh Products',
'rate_chip_good_prices': '💰 Good Prices',
'rate_chip_great_selection': '📦 Great Selection',
'rate_chip_excellent_service': '⭐ Excellent Service',

// Rate Chips - Negative
'rate_chip_slow_delivery': '🐌 Slow Delivery',
'rate_chip_hard_to_navigate': '😕 Hard to Navigate',
'rate_chip_limited_products': '📦 Limited Products',
'rate_chip_expensive': '💸 Expensive',
'rate_chip_needs_improvement': '🔧 Needs Improvement',
'rate_chip_app_crashes': '📱 App Crashes',


// ── EDIT PROFILE ─────────────────────────────────────────
'edit_profile': 'Edit Profile',
'edit_change_photo': 'Change Photo',
'edit_choose_from_gallery': 'Choose from Gallery',
'edit_take_photo': 'Take a Photo',
'edit_remove_photo': 'Remove Photo',
'edit_change_profile_photo': 'Change Profile Photo',

// Form Labels
'edit_full_name_label': 'FULL NAME',
'edit_email_label': 'EMAIL',
'edit_phone_label': 'PHONE NUMBER',

// Form Validators
'edit_name_required': 'Name is required',
'edit_name_min_length': 'Name must be at least 2 characters',
'edit_email_required': 'Email is required',
'edit_valid_email': 'Enter a valid email',
'edit_valid_phone': 'Enter a valid phone number',

// Save Button
'edit_save_changes': 'Save Changes',

// ── AUTH CONTROLLER ─────────────────────────────────────
// General Auth
'auth_error': 'Error',
'auth_success': 'Success',
'auth_coming_soon': 'Coming Soon',
'auth_cancel': 'Cancel',
'auth_login_failed': 'Login Failed',
'auth_account_created': 'Account created successfully',
'auth_account_deleted': 'Account Deleted',
'auth_account_deleted_message': 'Your account and all associated data have been permanently deleted.',
'auth_delete_failed': 'Delete Failed',
'auth_unable_to_delete': 'Unable to delete your account.',
'auth_something_wrong': 'Something went wrong. Please try again.',
'auth_google_failed': 'Google Sign In Failed',
'auth_facebook_not_implemented': 'Facebook Login not implemented yet',
'auth_confirm_identity': 'Confirm Identity',
'auth_confirm_identity_message': 'For security, please enter your password to confirm account deletion.',
'auth_enter_password': 'Enter your password',
'auth_confirm_delete': 'Confirm Delete',
'auth_reauthentication_failed': 'Re-authentication failed',
'auth_password_reset_sent': 'Password reset email sent successfully',

// Auth Error Messages
'auth_user_not_found': 'No account found with this email',
'auth_wrong_password': 'Incorrect password. Please try again',
'auth_invalid_email': 'Please enter a valid email address',
'auth_email_in_use': 'An account already exists with this email',
'auth_weak_password': 'Password must be at least 6 characters',
'auth_user_disabled': 'This account has been disabled',
'auth_too_many_requests': 'Too many attempts. Please try again later',
'auth_network_failed': 'No internet connection. Please check your network',
'auth_no_internet_title': 'No Internet',
'auth_no_internet': 'No internet connection — check your WiFi/data and try again.',
'auth_invalid_credential': 'Invalid credentials. Please check and try again',
'auth_account_exists_different': 'Account exists with a different sign-in method',
'auth_failed': 'Authentication failed. Please try again',
 "no_internet_title": "No internet connection",
  "no_internet_sub": "Please connect to the internet to see products",
  "no_products_title": "No products available",
  "no_products_sub": "Products will appear here when added",
  "offline": "Offline",
  "go_back": "Go back",


// ── ALL PRODUCTS VIEW ────────────────────────────────────

'search_all_products': 'Search all products...',
'show_all_products': 'Show All Products',
'all_products_loaded': 'All {count} products loaded',


// Sort Options
'sort_default': 'Default',
'sort_name': 'Name A–Z',
'sort_price_asc': 'Price: Low–High',
'sort_price_desc': 'Price: High–Low',


// ── ONBOARDING ───────────────────────────────────────────
'skip': 'Skip',
'start_ordering': 'Start Ordering  🛵',

// Page 1 - Doorstep
'onboarding_tag_1': 'BAHAWALPUR\'S OWN',
'onboarding_title_1': 'Everything You\nNeed, Delivered',
'onboarding_subtitle_1': 'Skip the trip to the market. Order fresh groceries from the comfort of your home and get them delivered right to your doorstep — no matter the weather outside.',

// Page 2 - Fresh
'onboarding_tag_2': 'HAND-PICKED QUALITY',
'onboarding_title_2': 'Fresher Than the\nMarket. Really.',
'onboarding_subtitle_2': 'We source directly from Bahawalpur\'s local markets every day. Hand-picked vegetables, fruits & dairy — same market price, often better quality than you\'d find yourself.',

// Page 3 - Anytime
'onboarding_tag_3': 'ALWAYS READY',
'onboarding_title_3': 'One Tap Away,\nAnytime You Need',
'onboarding_subtitle_3': 'Nobody home? Unexpected guests? Busy day? Just open the app and order in seconds. We deliver at market rate — and even less on many items. Your kitchen, always stocked.',

  // ── MISSING KEYS FIX (2026-12-23) ─────────────────────
  'remember_me': 'Remember me',
  'all_brands': 'All Brands',
  'all_types': 'All Types',
  'category': 'Category',
  'category_baby': 'Babies Item',
  'category_bakery': 'Bakery',
  'category_dairy': 'Dairy',
  'category_drinks': 'Drinks',
  'category_edible_grocery': 'Edible Grocery',
  'category_feminine': 'Feminine Care',
  'category_fresh': 'Fresh',
  'category_frozen': 'Frozen',
  'category_fruits': 'Fruits',
  'category_home': 'Home Care',
  'category_meat': 'Meat',
  'category_snacks': 'Snacks',
  'category_vegetables': 'Vegetables',
  'clear_filter': 'Clear Filter',
  'currently_unavailable': 'Currently unavailable',
  'edit_address_label': 'Address',
  'filter_by_brand': 'Filter by Brand',
  'filter_by_type': 'Filter by Type',
  'go_back': 'Go Back',
  'items_added': 'items added to cart',
  'message_send_failed': 'Message could not be sent. Please try again.',
  'message_sent': 'Message sent successfully',
  'more_from_brand': 'More from this brand',
  'no_brands_available': 'No brands available',
  'no_internet_sub': 'Please check your internet connection and try again.',
  'no_internet_title': 'No Internet Connection',
  'no_products_sub': 'Please try again later.',
  'no_products_title': 'No Products Found',
  'offline': 'You are offline',
  'offline_cached': 'Showing saved products (offline)',
  'optional': 'Optional',
  'not_available': 'is not available',
  'who_we_are_title': '🌿 Who We Are',
  'banner_whatsapp_message': 'Assalam o Alaikum! I want to order groceries. I am sending a photo of my list.',
};
