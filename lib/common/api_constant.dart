class APIConstant {
  // Production URL:
  // static const baseUrl = "https://shyamtilesadmin.on-forge.com";

  // Dev URL:
  //static const baseUrl = "https://shyamtiles-admin-panel-dev.on-forge.com";

  // Local MAMP URL (iOS Simulator / Mac):
   static const baseUrl = "http://127.0.0.1:8888/shyamtiles_admin_panel";

  static const userLogin = "$baseUrl/index.php/apis/Login";

  static const appBanners = "$baseUrl/index.php/apis/BannerImages";
  static const appGallery = "$baseUrl/index.php/apisR/GalleryImages";

  static const appContact = "$baseUrl/index.php/apis/ContactData";
  static const appProducts = "$baseUrl/index.php/apis/getProducts";

  static const addWishList = "${baseUrl}/index.php/apis/addWishList";
  static const removeFromWishList =
      "${baseUrl}/index.php/apis/removeFromWishList";
  static const sendEnquiry = "${baseUrl}/index.php/apis/sendEnquiry";
  static const sendBookings = "${baseUrl}/apis/sendBookings";
  static const getWishList = "${baseUrl}/index.php/apis/getWishList";

  static const productCategories = "$baseUrl/index.php/apis/productCategories";

  // Sign-up flow
  static const appSettings = "$baseUrl/index.php/apis/AppSettings";
  static const registerUser = "$baseUrl/index.php/apis/RegisterUser";

  // Receptionist & Visitors
  static const addVisitor = "$baseUrl/index.php/apis/addVisitor";
  static const addVisitorFollowUp =
      "$baseUrl/index.php/apis/addVisitorFollowUp";
  static const updateVisitor = "$baseUrl/index.php/apis/updateVisitor";
  static const getVisitors = "$baseUrl/index.php/apis/getVisitors";
  static const getSalesmen = "$baseUrl/index.php/apis/getSalesmen";
  static const ownerSalesmenPerformance =
      "$baseUrl/index.php/apis/owner/salesmen-performance";
  static const ownerSalesmanAdvances =
      "$baseUrl/index.php/apis/owner/salesman-advances";
  static const salesmanDashboard = "$baseUrl/index.php/apis/salesman/dashboard";
  static const addSalesmanContact = "$baseUrl/index.php/apis/addSalesmanContact";
  static const getSalesmanContacts = "$baseUrl/index.php/apis/getSalesmanContacts";
}
