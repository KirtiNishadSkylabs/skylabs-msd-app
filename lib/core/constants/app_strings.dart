class AppStrings {
  AppStrings._();

  // Validation
  static const emailRequired = 'Please enter your email address';
  static const emailInvalid = 'Enter a valid email address';
  static const phoneRequired = 'Please enter your phone number';
  static const phoneInvalid = 'Enter a valid 10-digit mobile number';
  static const otpRequired = 'Please enter the 6-digit code';
  static const otpInvalid = 'The code must be 6 digits';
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
  static const tagNew = 'New';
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
  static const back = 'Back';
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
  static const wishlistEmpty = 'Your wishlist is empty';
  static const wishlistEmptyHint =
      'Tap the heart on any deal or product to save it here.';
  static const cartEmpty = 'Your cart is empty';
  static const cartEmptyHint = 'Items you add to your cart will show up here.';
  static const accountComingSoon =
      'Your account details will appear here soon.';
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
}
