class AppStrings {
  AppStrings._();

  // Validation
  static const emailRequired = 'Please enter your email address';
  static const emailInvalid = 'Enter a valid email address';
  static const phoneRequired = 'Please enter your phone number';
  static const phoneInvalid = 'Enter a valid 10-digit mobile number';
  static const otpRequired = 'Please enter the 6-digit code';
  static const otpInvalid = 'The code must be 6 digits';
  static const nameRequired = 'Please enter your full name';
  static const addressRequired = 'Please enter your address';
  static const stateRequired = 'Please select your state';
  static const cityRequired = 'Please enter your city';
  static const pincodeRequired = 'Please enter your pincode';
  static const pincodeInvalid = 'Enter a valid 6-digit pincode';
  static const sessionSaveFailed =
      'Could not save your session. Please try again.';

  // Logout
  static const logout = 'Log out';
  static const logoutTitle = 'Log out?';
  static const logoutMessage = 'You will need to sign in again to continue.';
  static const cancel = 'Cancel';

  // Location
  static const locationPermissionTitle = 'Allow location access?';
  static const locationPermissionMessage =
      'MSD uses your location to show spas and deals near you. '
      'If you skip this, we will use an approximate location from your '
      'internet connection.';
  static const locationAllow = 'Allow';
  static const locationNotNow = 'Not now';
  static const changeLocationTitle = 'Change location';
  static const changeLocationHint = 'City or area';
  static const changeLocationInvalid = 'Enter at least 2 letters';
  static const useCurrentLocation = 'Use current location';
  static const apply = 'Apply';
  static const change = 'Change';
  static const placeNotFound =
      'We could not find that place. Try a nearby city or area.';
  static const locationDetecting = 'Detecting your location…';
  static const locationUnavailableShort = 'Location unavailable';
  static const locationUnavailable =
      'Could not determine your location. Please try again.';

  // Search
  static const searchTitle = 'Search';
  static const searchHint = 'Search spas, treatments...';
  static const searchAction = 'Search';
  static const suggestions = 'Suggestions';
  static const deals = 'Deals';
  static const products = 'Products';
  static const noDealsFound = 'No deals found';
  static const noProductsFound = 'No products found';
  static const noResultsFound = 'No results found';
  static const showDealsEverywhere = 'Show deals from everywhere';
  static String allIn(String category) => 'All $category';
  static const filters = 'Filters';
  static const filterLocation = 'Location';
  static const filterDistance = 'Distance';
  static const filterPrice = 'Price range';
  static const reset = 'Reset';
  static const applyFilters = 'Apply filters';
  static String withinKm(int km) => 'Within $km km';
  static String priceFrom(String p) => 'From $p';
  static String priceUpTo(String p) => 'Up to $p';
  static String priceBetween(String a, String b) => '$a – $b';
  static const tryAgain = 'Try again';
  static const addToCart = 'Add to cart';
  static const favorite = 'Favorite';
  static const comingSoon = 'Coming soon';
  static const addedToCart = 'Added to cart';
  static const packageDefault = 'Standard';
  static const selectYourPackage = 'SELECT YOUR PACKAGE';
  static const quantity = 'Quantity';
  static const total = 'Total';
  static const decreaseQuantity = 'Decrease quantity';
  static const increaseQuantity = 'Increase quantity';
  static const details = 'Details';
  static const whatYouGet = 'What you get';
  static const howToRedeem = 'How to redeem';
  static const howToRedeemBody =
      'Book a time with the branch before you visit.';
  static const cancellation = 'Cancellation';
  static const cancellationBody =
      'Free cancellation up to 24 hours before your appointment.';
  static const finePrint = 'Fine print';
  static const finePrintBody = 'Read the MSD Terms of Service';
  static const location = 'Location';
  static const getDirections = 'Get directions';
  static String callNumber(String phone) => 'Call $phone';
  static const hours = 'Hours';
  static const closed = 'Closed';
  static String aboutVendor(String name) => 'About $name';
  static String seeAllDealsFrom(String name) => 'See all deals from $name';
  static String percentOff(int n) => '$n% off';
  static const mapAttribution = 'OpenStreetMap contributors';
  static const couldNotOpenLink = 'Could not open that link';
  static const addingToCart = 'Adding to cart…';
  static const pleaseWait = 'Please wait…';
  static const addedToWishlist = 'Added to wishlist';
  static const removedFromWishlist = 'Removed from wishlist';
  static const signInRequired = 'Please sign in to continue';
  static const signIn = 'Sign in';
  static const choosePackage = 'Choose a package';
  static const aboutThisItem = 'About';
  static const termsAndConditions = 'Terms & conditions';
  static const returnPolicy = 'Return policy';
  static String packageMinutes(int m) => '$m min';
  static String imageCount(int n, int total) => '$n / $total';
  static const cardShowcase = 'Card showcase';
  static const favoriteAdd = 'Add to favorites';
  static const favoriteRemove = 'Remove from favorites';
  static String favoriteSave(String title) => 'Save $title';
  static String previousImage(String title) => 'Previous image of $title';
  static String nextImage(String title) => 'Next image of $title';
  static String imageOf(String title, int n, int count) =>
      '$title, image $n of $count';
  static String ratedOutOf5(num rating, int? reviews) =>
      'Rated $rating out of 5${reviews == null ? '' : ', $reviews reviews'}';
  static String scoreOutOf10(num score, String? label, int? reviews) =>
      'Score $score out of 10'
      '${label == null ? '' : ', $label'}'
      '${reviews == null ? '' : ', $reviews reviews'}';
  static String reviewCount(int n) => '$n reviews';
  static String offerActions(String title) => 'Actions for $title';
  static const loading = 'Loading';
  static const tagNew = 'New';
  static const tagProduct = 'Product';
  static const heroTitle = 'Spa, massage and beauty \ndeals near you';
  static const heroSubtitle =
      'Book verified spas and therapists in your city. Pay less and get '
      'instant confirmation.';
  static const featuredOffers = 'Featured offers';
  static String heroSlideOf(int page, int count) => 'Slide $page of $count';
  static const previousSlide = 'Previous slide';
  static const nextSlide = 'Next slide';
  static const howItWorks = 'How it works';
  static const howItWorksSubtitle =
      'Book a spa, massage or beauty treatment in three steps.';
  static const stepFindTitle = 'Find';
  static const stepFindBody =
      'Search or browse verified spas and therapists near you.';
  static const stepBookTitle = 'Book';
  static const stepBookBody =
      'Pick a deal and a time, then pay securely with Razorpay.';
  static const stepRelaxTitle = 'Relax';
  static const stepRelaxBody =
      'Get instant confirmation and enjoy your treatment.';
  static const tagDeal = 'Deal';
  static const tagHot = 'Hot';
  static const tagExpireSoon = 'Expire soon';
  static const componentShowcase = 'Component showcase';
  static const categories = 'Categories';
  static const showAllResults = 'Show all results';
  static String showAllResultsCount(int n) => 'Show all results ($n)';
  static const setLocation = 'Set';
  static const setLocationPrompt = "Set your location to see what's near you";
  static String noDealsWithin(int km) => 'No deals within $km km';
  static const chooseLocation = 'Choose location';
  static const noPlacesFound = 'No places found';
  static String subcategoryOf(String parent) => 'in $parent';

  // Errors
  static const connectionTimeout = 'Connection timed out. Please try again.';
  static const noInternet =
      'No internet connection. Please check your network.';
  static const badCertificate = 'Secure connection failed.';
  static const requestCancelled = 'Request was cancelled.';
  static const serverError = 'Server error. Please try again later.';
  static const tooManyRequests =
      'Too many attempts. Please wait a moment and try again.';
  static const somethingWentWrong = 'Something went wrong. Please try again.';

  // Bottom navigation + tabs
  static const navHome = 'Home';
  static const navCategories = 'Categories';
  static const navWishlist = 'Wishlist';
  static const navCart = 'Cart';
  static const navAccount = 'Account';
  static const categoriesEmpty = 'No categories available';
  static String subcategoriesCount(int n) =>
      n == 1 ? '1 sub-category' : '$n sub-categories';
  static const dealsByCategory = 'Deals by category';
  static const seeAll = 'See all';
  static String treatments = "treatments";
  static const wishlistEmpty = 'Your wishlist is empty';
  static const wishlistEmptyHint =
      'Tap the heart on any deal or product to save it here.';
  static const cartEmpty = 'Your cart is empty';
  static const cartEmptyHint = 'Items you add to your cart will show up here.';
  static String quantityLabel(int n) => 'Qty: $n';
  static const remove = 'Remove';
  static const dealBadge = 'Deal';
  static const productBadge = 'Product';
  static const moveToWishlist = 'Move to wishlist';
  static const orderSummary = 'Order Summary';
  static String subtotalItems(int n) =>
      n == 1 ? 'Subtotal (1 item)' : 'Subtotal ($n items)';
  static const priceRecalculated =
      'Price is recalculated server-side at checkout, before payment.';
  static const proceedToCheckout = 'Proceed to Checkout';
  static const continueBrowsing = 'Continue Browsing';
  static const checkoutSoon = 'Checkout is coming soon';

  // Checkout
  static const checkoutTitle = 'Checkout';
  static const stepYourDetails = 'Your Details';
  static const stepPayment = 'Payment';
  static const checkoutIntro =
      'Enter your contact and delivery information to continue.';
  static const fieldFullName = 'Full Name*';
  static const fieldMobile = 'Mobile Number*';
  static const fieldEmail = 'Email Address*';
  static const fieldAddress = 'Address*';
  static const fieldState = 'State*';
  static const fieldCity = 'City*';
  static const fieldPincode = 'Pincode*';
  static const backToCart = 'Back to cart';
  static const continueLabel = 'Continue';
  static const paymentSoon = 'Payment is coming soon';
  static const profileLoadFailed =
      'Could not load your saved details. You can fill the form in yourself.';
  static const checkoutEmpty = 'No items selected for checkout';
  static const paymentTitle = 'Payment Details';
  static const paymentIntro = 'Choose how you want to pay for this order.';
  static const deliveringTo = 'Delivering to';
  static const editDetails = 'Edit details';
  static const paymentMethod = 'Payment method';
  static const payOnline = 'Online payment';
  static const payOnlineHint = 'Razorpay: UPI, card or net banking';
  static const payCod = 'Cash on delivery';
  static const payCodHint = 'Pay when your order arrives';
  static String payingTo(String amount, String? vendor) => vendor == null
      ? "You're paying $amount."
      : "You're paying $amount to $vendor.";
  static String payAmount(String amount) => 'Pay $amount';
  static const placeOrder = 'Place order';
  static const codUnavailable =
      'Cash on delivery is not available yet. Please pay online.';
  static const back = 'Back';
  static const razorpayNote =
      "Razorpay handles the payment. Card, UPI and net banking details never reach MSD's servers.";
  static const creatingOrder = 'Creating your order…';
  static const orderPlaced = 'Order placed successfully';
  static const paymentSuccess = 'Payment successful';
  static const paymentFailed = 'Payment failed. Please try again.';
  static const paymentCancelled = 'Payment cancelled';
  static const paymentUnavailable =
      'Online payment could not be started. Please try again.';
  static const selectItem = 'Select item';
  static const openItem = 'Open details';
  static const movedToWishlist = 'Moved to wishlist';
  static const removedFromCart = 'Removed from cart';
  static String durationMin(int n) => '$n min';

  // Info pages (drawer)
  static const aboutUs = 'About Us';
  static const careers = 'Careers';
  static const privacyPolicy = 'Privacy Policy';
  static const termsOfService = 'Terms of Service';
  static const ourMission = 'Our mission';
  static const openPositions = 'Open positions';
  static const noContentYet =
      'Nothing to show here yet. Please check back soon.';
  static const noOpenPositions =
      'There are no open positions right now. Please check back soon.';
  static String lastUpdated(String date) => 'Last updated $date';

  // Account
  static const accountTitle = 'My account';
  static const statDeals = 'Deals';
  static const statPurchased = 'Purchased';
  static const accountSectionActivity = 'Activity';
  static const accountSectionHelp = 'Help';
  static const myProfile = 'My profile';
  static const myProfileHint = 'Contact and delivery details';
  static const myOrders = 'My orders';
  static const myOrdersHint = 'Track and review your purchases';
  static const support = 'Support';
  static const supportHint = 'Ask us about an order or your account';
  static const memberSinceLabel = 'Member since';
  static const profileContact = 'Contact';
  static const profileAddress = 'Delivery address';
  static const profileName = 'Name';
  static const profilePhone = 'Mobile number';
  static const profileEmail = 'Email';
  static const notProvided = 'Not provided';
  static const noAddressYet =
      'No delivery address saved yet. You can add one at checkout.';
  static const ordersEmpty = 'No orders yet';
  static const ordersEmptyHint =
      'Once you place an order, it will show up here.';
  static String orderShortId(String id) =>
      '#${(id.length > 8 ? id.substring(0, 8) : id).toUpperCase()}';
  static String orderItemsCount(int n) => n == 1 ? '1 item' : '$n items';
  static const supportIntro =
      'Send us a question about an order, a booking or your account. '
      'Your request reaches our support team with your account details.';
  static const supportNewRequest = 'New request';
  static const supportSubject = 'Subject*';
  static const supportMessage = 'Message*';
  static const supportSend = 'Send request';
  static const supportSending = 'Sending…';
  static const supportSubjectRequired = 'Please enter a subject';
  static const supportMessageRequired = 'Please enter your message';
  static const supportSent = 'Request sent. We will get back to you soon.';
}
