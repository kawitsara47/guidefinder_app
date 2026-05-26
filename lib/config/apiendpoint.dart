class ApiEndpoints {
  static const String _baseUrl = "https://guidefinder-api.onrender.com";

  // --- หมวดหมู่ Auth ---
  static const String login = "$_baseUrl/auth/login";

  // --- หมวดหมู่ Admin ---
  static const String getAllAdmins = "$_baseUrl/admin/admin";
  static const String createAdmin = "$_baseUrl/admin";
  static const String updateMyAdminProfile = "$_baseUrl/admin/admin/profile/me";
  static String getAdminById(int id) => "$_baseUrl/admin/admin/$id";
  static String updateAdmin(int id) => "$_baseUrl/admin/admin/$id";
  static String deleteAdmin(int id) => "$_baseUrl/admin/admin/$id";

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
  static String saveReview() => "$_baseUrl/customer/reviews";

  // --- หมวดหมู่ Guide (/guide) ---
  static const String getAllGuides = "$_baseUrl/guide";
  static const String registerGuide = "$_baseUrl/guide/register_guides";
  static String deleteGuide(int id) => "$_baseUrl/guide/$id";
  static String approveGuide(String gid) => "$_baseUrl/guide/approve/$gid";
  static String rejectGuide(String gid) => "$_baseUrl/guide/reject/$gid";
  static String getGuideDetail(int gid) => "$_baseUrl/guide/$gid";
  static String getGuideById(int id) => "$_baseUrl/guide/profile/$id";
  static String updateGuideProfile(int id) => "$_baseUrl/guide/profile/$id";
  static String deleteGuideProfile(int id) => "$_baseUrl/guide/profile/$id";
  static String guidesByProvince(String province) =>
      "$_baseUrl/guide/province/$province";
  static String reviewsGuide(String gid) => "$_baseUrl/reviews/guide/$gid";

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
  static String acceptBooking(String bookingId) => "$_baseUrl/booking/booking/accept/$bookingId";
  static String finishBooking(String bookingId) => "$_baseUrl/booking/booking/finish/$bookingId";
  static String getGuideBookings(String gid) => "$_baseUrl/booking/booking/guide/$gid";
  static String getBookingHistory(String id) => "$_baseUrl/booking/history/customer/$id";
  static String reviewsLocation(String travelId) => "$_baseUrl/reviews/location/$travelId";
}
