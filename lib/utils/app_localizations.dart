class AppLocalizations {
  // App Title
  static const String appTitle = 'Хувийн Санхүү';

  // Navigation
  static const String dashboard = 'Хяналтын самбар';
  static const String transactions = 'Гүйлгээ';
  static const String accounts = 'Данс';
  static const String analytics = 'Шинжилгээ';
  static const String settings = 'Тохиргоо';

  // Dashboard
  static const String totalBalance = 'Нийт үлдэгдэл';
  static const String income = 'Орлого';
  static const String expense = 'Зарлага';
  static const String net = 'Цэвэр';
  static const String recentTransactions = 'Сүүлийн гүйлгээнүүд';
  static const String viewAll = 'Бүгдийг харах';
  static const String addAccount = 'Данс нэмэх';
  static const String addTransaction = 'Гүйлгээ нэмэх';
  static const String noAccountsYet = 'Данс байхгүй байна';
  static const String noTransactionsYet = 'Гүйлгээ байхгүй байна';

  // Transactions
  static const String addTransactionTitle = 'Гүйлгээ нэмэх';
  static const String editTransactionTitle = 'Гүйлгээ засах';
  static const String searchTransactions = 'Гүйлгээ хайх...';
  static const String filterTransactions = 'Шүүлт';
  static const String noTransactionsFound = 'Гүйлгээ олдсонгүй';
  static const String tapToAdd = '+ товч дараад гүйлгээ нэмнэ үү';
  static const String amount = 'Дүн';
  static const String account = 'Данс';
  static const String category = 'Ангилал';
  static const String date = 'Огноо';
  static const String description = 'Тайлбар';
  static const String paymentMethod = 'Төлбөрийн арга';
  static const String tags = 'Шошго (таслалаар тусгаарлагдсан)';
  static const String tagsHint = 'жишээ: бизнес, хувийн, яаралтай';
  static const String note = 'Тэмдэглэл';
  static const String saveTransaction = 'Гүйлгээ хадгалах';
  static const String deleteTransaction = 'Гүйлгээ устгах';
  static const String areYouSureDelete = 'Энэ гүйлгээг устгахдаа итгэлтэй байна уу?';
  static const String transactionDeleted = 'Гүйлгээ амжилттай устгалаа';
  static const String transactionSaved = 'Гүйлгээ амжилттай хадгалагдлаа';
  static const String edit = 'Засах';
  static const String delete = 'Устгах';
  static const String cancel = 'Цуцлах';
  static const String apply = 'Хэрэглэх';
  static const String clear = 'Цэвэрлэх';
  static const String type = 'Төрөл';
  static const String all = 'Бүгд';
  static const String startDate = 'Эхлэх огноо';
  static const String endDate = 'Дуусах огноо';

  // Accounts
  static const String addAccountTitle = 'Данс нэмэх';
  static const String editAccountTitle = 'Данс засах';
  static const String accountName = 'Дансны нэр';
  static const String accountType = 'Дансны төрөл';
  static const String initialBalance = 'Эхний үлдэгдэл';
  static const String color = 'Өнгө';
  static const String saveAccount = 'Данс хадгалах';
  static const String accountCreated = 'Данс амжилттай үүсгэлээ';
  static const String accountUpdated = 'Данс амжилттай шинэчлэгдлээ';
  static const String noAccounts = 'Данс байхгүй байна';

  // Payment Methods
  static const String cash = 'Бэлэн мөнгө';
  static const String card = 'Карт';
  static const String bankTransfer = 'Банкны шилжүүлэг';
  static const String digitalWallet = 'Цахим хэтэвч';
  static const String other = 'Бусад';

  // Account Types
  static const String cashType = 'Бэлэн мөнгө';
  static const String bankType = 'Банк';
  static const String creditCardType = 'Зээлийн карт';
  static const String savingsType = 'Хадгаламж';
  static const String investmentType = 'Хөрөнгө оруулалт';
  static const String otherType = 'Бусад';

  // Categories
  static const String salary = 'Цалин';
  static const String freelance = 'Чөлөөт ажил';
  static const String gifts = 'Бэлэг';
  static const String investment = 'Хөрөнгө оруулалт';
  static const String otherIncome = 'Бусад орлого';
  static const String food = 'Хоол';
  static const String transport = 'Тээвэр';
  static const String entertainment = 'Амралт';
  static const String utilities = 'Үйлчилгээ';
  static const String healthcare = 'Эрүүл мэнд';
  static const String shopping = 'Дэлгүүр';
  static const String education = 'Боловсрол';
  static const String bills = 'Төлбөр';
  static const String otherExpense = 'Бусад зарлага';

  // Budgets
  static const String budgets = 'Төсөв';
  static const String budgetProgress = 'Төсвийн явц';
  static const String addBudget = 'Төсөв нэмэх';
  static const String editBudget = 'Төсөв засах';
  static const String budgetLimit = 'Төсвийн хязгаар';
  static const String remaining = 'Үлдсэн';
  static const String overBudget = 'Төсөв хэтэрсэн';
  static const String noBudgetsSet = 'Төсөв тохируулаагүй байна';
  static const String deleteBudget = 'Төсөв устгах';
  static const String areYouSureDeleteBudget = 'Энэ төсөвийг устгахдаа итгэлтэй байна уу?';
  static const String budgetDeleted = 'Төсөв амжилттай устгалаа';

  // Recurring Transactions
  static const String recurringTransactions = 'Давтагдах гүйлгээ';
  static const String addRecurringTransaction = 'Давтагдах гүйлгээ нэмэх';
  static const String editRecurringTransaction = 'Давтагдах гүйлгээ засах';
  static const String recurrence = 'Давтамж';
  static const String daily = 'Өдөр бүр';
  static const String weekly = 'Долоо хоног бүр';
  static const String monthly = 'Сар бүр';
  static const String yearly = 'Жил бүр';
  static const String active = 'Идэвхтэй';
  static const String inactive = 'Идэвхгүй';
  static const String noRecurringTransactions = 'Давтагдах гүйлгээ байхгүй';
  static const String deleteRecurringTransaction = 'Давтагдах гүйлгээ устгах';
  static const String areYouSureDeleteRecurring = 'Энэ давтагдах гүйлгээг устгахдаа итгэлтэй байна уу?';
  static const String recurringTransactionDeleted = 'Давтагдах гүйлгээ амжилттай устгалаа';
  static const String saveRecurringTransaction = 'Давтагдах гүйлгээ хадгалах';
  static const String deactivate = 'Идэвхгүй болгох';
  static const String activate = 'Идэвхжүүлэх';

  // Analytics
  static const String incomeVsExpense = 'Орлого ба Зарлага';
  static const String incomeByCategory = 'Ангиллаар орлого';
  static const String expenseByCategory = 'Ангиллаар зарлага';
  static const String topSpendingCategories = 'Хамгийн их зарцуулалт';

  // Settings
  static const String appearance = 'Гадаад байдал';
  static const String theme = 'Сэдэв';
  static const String system = 'Систем';
  static const String light = 'Гэрэл';
  static const String dark = 'Харанхуй';
  static const String management = 'Удирдлага';
  static const String data = 'Өгөгдөл';
  static const String exportData = 'Өгөгдөл экспортлох';
  static const String exportTransactionsCSV = 'Гүйлгээг CSV форматаар экспортлох';
  static const String about = 'Тухай';
  static const String version = 'Хувилбар';
  static const String dataExported = 'Өгөгдөл экспортлогдлоо';

  // Onboarding
  static const String trackYourFinances = 'Санхүүгээ хянах';
  static const String trackYourFinancesDesc = 'Ангилал, тайлбар бүхий орлого, зарлагыг хялбараар бүртгэх.';
  static const String multipleAccounts = 'Олон данс';
  static const String multipleAccountsDesc = 'Бэлэн мөнгө, банкны данс, зээлийн карт гэх мэтийг нэг газар удирдах.';
  static const String smartAnalytics = 'Ухаалаг шинжилгээ';
  static const String smartAnalyticsDesc = 'Зарцуулалтын хэв маягийг график, дүн шинжилгээгээр харуулах.';
  static const String budgetManagement = 'Төсвийн удирдлага';
  static const String budgetManagementDesc = 'Ангиллаар сарын төсөв тогтоож, явцыг хянах.';
  static const String getStarted = 'Эхлэх';
  static const String next = 'Дараах';
  static const String previous = 'Өмнөх';

  // Splash
  static const String personalFinance = 'Хувийн Санхүү';

  // Validation Messages
  static const String pleaseEnterAmount = 'Дүн оруулна уу';
  static const String pleaseEnterValidAmount = 'Зөв дүн оруулна уу';
  static const String pleaseSelectAccount = 'Данс сонгоно уу';
  static const String pleaseSelectCategory = 'Ангилал сонгоно уу';
  static const String pleaseEnterAccountName = 'Дансны нэр оруулна уу';
  static const String pleaseEnterInitialBalance = 'Эхний үлдэгдэл оруулна уу';
  static const String pleaseFillAllFields = 'Бүх талбарыг бөглөнө үү';
  static const String pleaseEnterValidBalance = 'Зөв үлдэгдэл оруулна уу';
  static const String pleaseSelectAccountAndCategory = 'Данс болон ангилал сонгоно уу';
  static const String insufficientBalance = 'Үлдэгдэл хүрэлцэхгүй байна';
  static const String insufficientBalanceDetails = 'Дансны үлдэгдэл хүрэлцэхгүй байна. Үлдэгдэл:';
}

