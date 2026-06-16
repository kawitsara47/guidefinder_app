class ApiEndpoints {
  static const String _baseUrl = "https://guidefinder-api.onrender.com";

  // --- หมวดหมู่ Auth ---
  static const String login = "$_baseUrl/auth/login";
  static const String forgotPassword = "$_baseUrl/auth/forgot-password";
  static const String resetPassword = "$_baseUrl/auth/reset-password";
  static const String verifypinPassword = "$_baseUrl/auth/verify-pin";

  // --- หมวดหมู่ Admin ---
  static const String getAllAdmins = "$_baseUrl/admin/alladmin";
  static const String createAdmin = "$_baseUrl/admin/add/admin";
  static const String getMyAdminProfile = "$_baseUrl/admin/profile/me";
  static const String updateMyAdminProfile = "$_baseUrl/admin/profile/me";
  static String searchAdminBySuperAdmin(String keyword) => "$_baseUrl/admin/superadmin/admin/search?keyword=$keyword";
  static String getAdminById(int id) => "$_baseUrl/admin/admin/$id";
  static String updateAdmin(int id) => "$_baseUrl/admin/editadmin/$id";
  static String deleteAdmin(int id) => "$_baseUrl/admin/deleteadmin/$id";
 // static String updateGuide(int id) => "$_baseUrl/admin/guides/$id";
  static String deleteGuideByadmin(int id) => "$_baseUrl/admin/guides/$id";
 // static String updateCustomer(int id) => "$_baseUrl/admin/customers/$id";
  static String deleteCustomerByAdmin(int id) => "$_baseUrl/admin/account/$id";
  


  // --- หมวดหมู่ Customer (/customer) ---
  static const String getAllCustomers = "$_baseUrl/customer/customers";
  static const String registerCustomer = "$_baseUrl/customer/register";
  static String getProfile(int id) => "$_baseUrl/customer/profile/$id";
  static String updateCustomerProfile(int id) => "$_baseUrl/customer/profile/$id";
  static String deleteCustomer(int id) => "$_baseUrl/customer/account/delete/$id";
  static const String logout = "$_baseUrl/customer/logout";
  static String addFavoritePlace = "$_baseUrl/customer/favorite/add";
  static String getFavoritePlaces(int cusId) => "$_baseUrl/customer/favorite/$cusId";
  static String deleteFavoritePlace(int favoriteId) => "$_baseUrl/customer/favorite/delete/$favoriteId";

  // --- หมวดหมู่ Guide (/guide) ---
  static const String getAllGuides = "$_baseUrl/guide";
  static const String registerGuide = "$_baseUrl/guide/register_guides";
  static String get checkDuplicate => "$_baseUrl/guide/check-duplicate";
  static String deleteGuide(int id) => "$_baseUrl/guide/$id";
  static String approveGuide(String gid) => "$_baseUrl/guide/approve/$gid";
  static String rejectGuide(String gid) => "$_baseUrl/guide/reject/$gid";
  static String getGuideDetail(int gid) => "$_baseUrl/guide/$gid";
  static String getGuideById(int id) => "$_baseUrl/guide/profile/$id";
  static String updateGuideProfile(int id) => "$_baseUrl/guide/profile/$id";
  static String reSubmitGuide(int id) => "$_baseUrl/guide/re-submit/$id";
  static String deleteGuideProfile(int id) => "$_baseUrl/guide/profile/$id";
  static String guidesByProvince(String province) => "$_baseUrl/guide/province/$province";

  // --- หมวดหมู่ Location (/location) ---
  static const String locations = "$_baseUrl/location/location";
  static const String locationTypes = "$_baseUrl/location/location_type";
  static const String locationTravel = "$_baseUrl/location/location_travel";
  static String locationTravelByType(int id) => "$_baseUrl/location/location_travel/type/$id";
  static String getLocationDetail(int id) => "$_baseUrl/location/location_travel/detail/$id";

  // --- หมวดหมู่ Package (/package) ---
  static const String addProvincePackage = "$_baseUrl/package/province_package";

  // --- หมวดหมู่ Booking (/booking) ---
  static const String booking = "$_baseUrl/booking/booking";
  // static String getGuideBookings(String gid) => "$_baseUrl/booking/booking/$gid";
  static String getCustomerBookings(String cid) => "$_baseUrl/booking/booking/customer/$cid";
  static String getUnavailableDates(int gid) =>  "$_baseUrl/booking/booking/unavailable/$gid";
  static String cancelBooking(String bid) => "$_baseUrl/booking/booking/cancel/$bid";
  static String bookingDetail(String bookingId) => "$_baseUrl/booking/booking/detail/$bookingId";
  static String getGuideBookingDetail(String bookingId) => "$_baseUrl/booking/booking/guide/detail/$bookingId";
  static String guideCancelBooking(String bookingId) => "$_baseUrl/booking/booking/guide/cancel/$bookingId";
  static String acceptBooking(String bookingId) => "$_baseUrl/booking/booking/accept/$bookingId";
  static String startBooking(int id) => "$_baseUrl/booking/booking/start/$id";
  static String finishBooking(String bookingId) => "$_baseUrl/booking/booking/finish/$bookingId";
  static String getGuideBookings(String gid) => "$_baseUrl/booking/booking/guide/$gid";
  static String getBookingHistory(String id) => "$_baseUrl/booking/history/customer/$id";
  static String unreadNotification(String customerId) => "$_baseUrl/booking/notification/unread/$customerId";
  static String markNotificationRead(String customerId) => "$_baseUrl/booking/notification/read/$customerId";

  // --- หมวดหมู่ review (/review) ---
  static String reviewGuide() => "$_baseUrl/review/guide";
  static String getGuideReviews(String guideId) => "$_baseUrl/review/guide/$guideId";
  static String reviewPlace() => "$_baseUrl/review/place";
  static String getPlaceReviews(String placeId) => "$_baseUrl/review/place/$placeId";

}
