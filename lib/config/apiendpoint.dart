class ApiEndpoints {
  // ✅ ตรวจสอบ URL ของ Render ให้ดีว่ามี /api ต่อท้ายไหม (ปกติ Express มักจะตั้งไว้)
  static const String _baseUrl = "https://guidefinder-api.onrender.com"; 

  // --- หมวดหมู่ Auth ---
  static const String login = "$_baseUrl/auth/login";

  // --- หมวดหมู่ Customer (/customer) ---
  static const String getAllCustomers = "$_baseUrl/customer/customers";
  static const String registerCustomer = "$_baseUrl/customer/register_customers";
  static const String testCloudinary = "$_baseUrl/customer/test-cloudinary";

  // --- หมวดหมู่ Guide (/guide) ---
  static const String getAllGuides = "$_baseUrl/guide"; // แนะนำให้เอา / ออกถ้า Backend ใช้ router.get("/")
  static const String registerGuide = "$_baseUrl/guide/register_guides";
  static String approveGuide(String gid) => "$_baseUrl/guide/approve/$gid";
  static String rejectGuide(String gid) => "$_baseUrl/guide/reject/$gid";
  static String getGuideById(String gid) =>"$_baseUrl/guide/guides/$gid";


  // --- หมวดหมู่ Location (/location) ---
  static const String locations = "$_baseUrl/location/location"; 
  static const String locationTypes = "$_baseUrl/location/location_type";

  // --- หมวดหมู่ Package (/package) ---
  static const String addProvincePackage = "$_baseUrl/package/province_package";

  // --- หมวดหมู่ Booking (/booking) ---
  static const String booking = "$_baseUrl/booking/booking";
  static String getGuideBookings(String gid) => "$_baseUrl/booking/booking/$gid";
}