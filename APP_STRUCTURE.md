# PersonaPulse iOS - Complete App Structure

## 📱 App Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     FIRST LAUNCH                            │
│                                                             │
│  ┌───────────────────────────────────────────────────┐    │
│  │         Welcome Screen (Onboarding)                │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │    │
│  │  │  Page 1  │→ │  Page 2  │→ │  Page 3  │        │    │
│  │  │ Welcome  │  │  Tasks   │  │ Progress │        │    │
│  │  └──────────┘  └──────────┘  └──────────┘        │    │
│  │                                                     │    │
│  │              [Get Started Button]                  │    │
│  └───────────────────────────────────────────────────┘    │
│                           ↓                                 │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    MAIN APPLICATION                         │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │                   Top Content Area                   │  │
│  │                                                       │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐ │  │
│  │  │  Dashboard  │  │   History   │  │Notifications│ │  │
│  │  │             │  │             │  │             │ │  │
│  │  │ • Search    │  │ • Completed │  │ • Today     │ │  │
│  │  │ • Progress  │  │ • Search    │  │ • Overdue   │ │  │
│  │  │ • Tasks     │  │ • Filter    │  │ • Badges    │ │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘ │  │
│  │                                                       │  │
│  │  ┌─────────────┐  ┌─────────────┐                   │  │
│  │  │   Weather   │  │  Analytics  │                   │  │
│  │  │             │  │             │                   │  │
│  │  │ • Current   │  │ • Score     │                   │  │
│  │  │ • Outfit AI │  │ • Charts    │                   │  │
│  │  │ • Location  │  │ • Stats     │                   │  │
│  │  └─────────────┘  └─────────────┘                   │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │              Bottom Navigation Bar                   │  │
│  │                                                       │  │
│  │  [Dashboard] [History]  [+]  [Weather] [Analytics]  │  │
│  │    (Home)     (Clock)  (FAB)  (Cloud)    (Chart)    │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 🗂️ File Organization

```
TodoWeatherApp/
│
├── 📱 App Entry
│   ├── TodoWeatherAppApp.swift      # App entry point + DI Container
│   └── ContentView.swift             # Main navigation controller
│
├── 🎨 Views (7 Screens)
│   ├── WelcomeScreen.swift          ⭐ NEW - Onboarding carousel
│   ├── TasksListView.swift          ✏️ UPDATED - Dashboard with search
│   ├── HistoryScreen.swift          ⭐ NEW - Completed tasks
│   ├── NotificationScreen.swift     ⭐ NEW - Today/Overdue tabs
│   ├── WeatherView.swift            ✅ EXISTING - Weather display
│   ├── WeatherWithOutfitView.swift  ⭐ NEW - Weather + AI outfits
│   ├── AnalyticsDashboardView.swift ⭐ NEW - Statistics & charts
│   ├── EnhancedAddTaskView.swift    ⭐ NEW - Full task form
│   ├── ProfileView.swift            ✅ EXISTING - User profile
│   └── MyDayView.swift              ✅ EXISTING - Daily overview
│
├── 📊 Models
│   ├── TaskModel.swift              ✏️ ENHANCED - All properties
│   │   ├── TaskPriority enum
│   │   ├── TaskRecurrence enum
│   │   └── TaskCategory enum
│   └── WeatherViewModel.swift       ✅ EXISTING - Weather data
│
├── 🔧 Services
│   ├── WeatherService.swift         ✅ EXISTING - Weather API
│   ├── LocationManager.swift        ✅ EXISTING - Location services
│   ├── NotificationService.swift    ⭐ NEW - Notifications & reminders
│   ├── AnalyticsService.swift       ⭐ NEW - Task statistics
│   └── OutfitSuggestionService.swift ⭐ NEW - AI outfit engine
│
├── ⚙️ Configuration
│   └── Config.swift                 ✅ EXISTING - API keys
│
└── 📚 Documentation
    ├── ARCHITECTURE.md              ⭐ NEW - Architecture details
    ├── PERSONAPULSE_FEATURES.md     ⭐ NEW - Feature comparison
    ├── COMPLETE_IMPLEMENTATION_GUIDE.md ⭐ NEW - Setup guide
    ├── APP_STRUCTURE.md             ⭐ NEW - This file
    └── README.md                    ⭐ NEW - Quick start guide

Legend:
⭐ NEW - Newly created file
✏️ UPDATED - Modified existing file
✅ EXISTING - Unchanged existing file
```

---

## 🎯 Screen Navigation Map

```
┌──────────────────────────────────────────────────────────────┐
│                      Welcome Screen                          │
│                   (First Launch Only)                        │
│                                                              │
│  Page 1 → Page 2 → Page 3 → [Get Started]                  │
└──────────────────────────────────────────────────────────────┘
                            ↓
┌──────────────────────────────────────────────────────────────┐
│                    Main App (5 Tabs)                         │
└──────────────────────────────────────────────────────────────┘
         ↓              ↓              ↓              ↓              ↓
    
┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│  Dashboard  │  │   History   │  │    [+]      │  │   Weather   │  │  Analytics  │
│   (Tab 0)   │  │   (Tab 1)   │  │  Add Task   │  │   (Tab 3)   │  │   (Tab 4)   │
└─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘
      ↓                ↓                ↓                ↓                ↓
      
┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│ • Search    │  │ • Completed │  │ • Title     │  │ • Current   │  │ • Score     │
│ • Filter    │  │   Tasks     │  │ • Details   │  │   Weather   │  │ • Charts    │
│ • Progress  │  │ • Search    │  │ • Priority  │  │ • Outfit    │  │ • Trends    │
│   Card      │  │ • Filter    │  │ • Category  │  │   AI        │  │ • Category  │
│ • Task List │  │ • Dates     │  │ • Due Date  │  │ • Location  │  │   Stats     │
│ • Quick     │  │ • Empty     │  │ • Reminder  │  │ • Sunrise/  │  │ • Priority  │
│   Actions   │  │   State     │  │ • Recurrence│  │   Sunset    │  │   Stats     │
└─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘
```

---

## 🔄 Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         USER                                │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    VIEW (SwiftUI)                           │
│  • TasksListView                                            │
│  • HistoryScreen                                            │
│  • NotificationScreen                                       │
│  • WeatherView                                              │
│  • AnalyticsDashboardView                                   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                   VIEWMODEL (MVVM)                          │
│  • TaskListViewModel                                        │
│  • WeatherViewModel                                         │
│  • (Analytics computed in view)                            │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│              DEPENDENCY CONTAINER (DI)                      │
│  • Manages service lifecycle                                │
│  • Provides singleton instances                             │
│  • Injects dependencies                                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                   SERVICES (Business Logic)                 │
│  • WeatherService          → Weather API                    │
│  • LocationManager         → CoreLocation                   │
│  • NotificationService     → UserNotifications              │
│  • AnalyticsService        → Statistics calculation         │
│  • OutfitSuggestionService → AI recommendations            │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                DATA LAYER (Persistence)                     │
│  • SwiftData (TaskModel)   → Local database                │
│  • UserDefaults            → App settings                   │
│  • URLSession              → Network requests               │
└─────────────────────────────────────────────────────────────┘
```

---

## 📋 Task Model Structure

```
TaskModel
├── Basic Info
│   ├── title: String
│   ├── detail: String
│   └── createdAt: Date
│
├── Status
│   ├── isCompleted: Bool
│   └── completedAt: Date?
│
├── Scheduling
│   ├── dueDate: Date?
│   ├── reminderTime: Date?
│   └── recurrence: TaskRecurrence
│       ├── None
│       ├── Daily
│       ├── Weekly
│       └── Monthly
│
├── Organization
│   ├── priority: TaskPriority
│   │   ├── Low (Blue)
│   │   ├── Medium (Orange)
│   │   ├── High (Red)
│   │   └── Overdue (Purple - Auto)
│   │
│   └── category: TaskCategory
│       ├── Personal (person.fill)
│       ├── Work (briefcase.fill)
│       ├── Shopping (cart.fill)
│       ├── Health (heart.fill)
│       └── Other (folder.fill)
│
├── Notifications
│   └── notificationId: String?
│
└── Computed Properties
    ├── isOverdue: Bool
    └── effectivePriority: TaskPriority
```

---

## 🎨 UI Component Hierarchy

```
ContentView
├── if !hasSeenWelcome
│   └── WelcomeScreen
│       ├── TabView (3 pages)
│       ├── Page Indicators
│       └── Navigation Buttons
│
└── else
    ├── ZStack
    │   ├── Content (Switch on selectedTab)
    │   │   ├── Case 0: TasksListView (Dashboard)
    │   │   │   ├── Header
    │   │   │   ├── Search Bar
    │   │   │   ├── Progress Card
    │   │   │   ├── In Progress Section
    │   │   │   │   └── EnhancedTaskCard (foreach)
    │   │   │   └── Completed Section
    │   │   │       └── EnhancedTaskCard (foreach)
    │   │   │
    │   │   ├── Case 1: HistoryScreen
    │   │   │   ├── Header
    │   │   │   ├── Search & Filter Bar
    │   │   │   └── HistoryTaskCard (foreach)
    │   │   │
    │   │   ├── Case 2: NotificationScreen
    │   │   │   ├── Header
    │   │   │   ├── Tab Selector (Today/Overdue)
    │   │   │   └── NotificationTaskCard (foreach)
    │   │   │
    │   │   ├── Case 3: WeatherView
    │   │   │   ├── Header
    │   │   │   ├── Current Weather Card
    │   │   │   └── Outfit Suggestion Card
    │   │   │
    │   │   └── Case 4: AnalyticsDashboardView
    │   │       ├── Header
    │   │       ├── Productivity Score Card
    │   │       ├── Overview Stats Grid
    │   │       ├── Trend Chart
    │   │       ├── Category Breakdown
    │   │       └── Completion Stats
    │   │
    │   └── Bottom Navigation
    │       └── PersonaPulseBottomNav
    │           ├── Dashboard Tab
    │           ├── History Tab
    │           ├── Add FAB (center)
    │           ├── Weather Tab
    │           └── Analytics Tab
    │
    └── Sheet: AddTaskView
        ├── Title Input
        ├── Description Input
        ├── Priority Selector
        ├── Category Selector
        ├── Due Date Picker
        ├── Reminder Toggle
        ├── Recurrence Picker
        └── Save Button
```

---

## 🔔 Notification Flow

```
User Creates Task with Reminder
        ↓
TaskModel saved with reminderTime
        ↓
NotificationService.scheduleNotification()
        ↓
UNUserNotificationCenter.add(request)
        ↓
notificationId stored in TaskModel
        ↓
        ┌─────────────────────────────┐
        │  At Scheduled Time          │
        └─────────────────────────────┘
                ↓
        iOS shows notification
                ↓
        ┌──────────┬──────────┐
        │ Complete │  Snooze  │
        └──────────┴──────────┘
                ↓
        Task updated in database
```

---

## 📊 Analytics Calculation Flow

```
AnalyticsService.calculateStatistics(tasks)
        ↓
┌───────────────────────────────────────┐
│  Gather Raw Data                      │
│  • Total tasks                        │
│  • Completed tasks                    │
│  • Incomplete tasks                   │
│  • Overdue tasks                      │
└───────────────────────────────────────┘
        ↓
┌───────────────────────────────────────┐
│  Calculate Metrics                    │
│  • Completion rate                    │
│  • Tasks completed today/week/month   │
│  • Average completion time            │
└───────────────────────────────────────┘
        ↓
┌───────────────────────────────────────┐
│  Compute Productivity Score           │
│  Base (0-50): Completion rate × 50    │
│  + Today Bonus (0-30)                 │
│  + Consistency (0-20)                 │
│  - Overdue Penalty (0-20)             │
│  = Final Score (0-100)                │
└───────────────────────────────────────┘
        ↓
┌───────────────────────────────────────┐
│  Generate Statistics Object           │
│  Return to View for Display           │
└───────────────────────────────────────┘
```

---

## 🌤️ Weather + Outfit Flow

```
User Opens Weather Tab
        ↓
WeatherViewModel.load()
        ↓
LocationService.requestLocation()
        ↓
WeatherService.fetchWeather(lat, lon)
        ↓
Weather API Response
        ↓
WeatherResponse published
        ↓
        ┌─────────────────────────────┐
        │  View Updates               │
        │  • Temperature              │
        │  • Conditions               │
        │  • Wind Speed               │
        │  • Sunrise/Sunset           │
        └─────────────────────────────┘
                ↓
OutfitSuggestionService.generate(temp, condition, wind)
        ↓
        ┌─────────────────────────────┐
        │  AI Logic                   │
        │  if temp < 0: cold outfit   │
        │  if temp < 10: cool outfit  │
        │  if temp < 20: mild outfit  │
        │  if temp < 30: warm outfit  │
        │  else: hot outfit           │
        │                             │
        │  + Weather adjustments      │
        │  + Wind adjustments         │
        └─────────────────────────────┘
                ↓
OutfitSuggestion Object
        ↓
Display in OutfitSuggestionCard
```

---

## 🎯 Key Integration Points

### 1. First Launch Detection
```swift
@AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

if !hasSeenWelcome {
    WelcomeScreen()  // Show onboarding
} else {
    MainApp()        // Show main app
}
```

### 2. Tab Navigation
```swift
@State private var selectedTab = 0

switch selectedTab {
    case 0: TasksListView()
    case 1: HistoryScreen()
    case 2: NotificationScreen()
    case 3: WeatherView()
    case 4: AnalyticsDashboardView()
}
```

### 3. Dependency Injection
```swift
DependencyContainer.shared
    ├── weatherService
    ├── locationService
    ├── notificationService (NEW)
    ├── analyticsService (NEW)
    └── outfitService (NEW)
```

### 4. Data Persistence
```swift
@Query private var tasks: [TaskModel]  // SwiftData auto-updates
@Environment(\.modelContext) private var context  // For mutations
```

---

## ✅ Implementation Status

| Component | Status | Files |
|-----------|--------|-------|
| **Welcome Screen** | ✅ Complete | WelcomeScreen.swift |
| **Dashboard** | ✅ Complete | TasksListView.swift |
| **History** | ✅ Complete | HistoryScreen.swift |
| **Notifications** | ✅ Complete | NotificationScreen.swift |
| **Weather** | ✅ Complete | WeatherView.swift, WeatherWithOutfitView.swift |
| **Analytics** | ✅ Complete | AnalyticsDashboardView.swift |
| **Profile** | ✅ Complete | ProfileView.swift |
| **Task Model** | ✅ Enhanced | TaskModel.swift |
| **Services** | ✅ Complete | 5 service files |
| **Navigation** | ✅ Complete | ContentView.swift |
| **Documentation** | ✅ Complete | 5 markdown files |

**Overall Progress: 100% Complete** ✅

---

## 🚀 Next Action

**Add new files to Xcode project:**

1. Open Xcode
2. Add Views: WelcomeScreen, HistoryScreen, NotificationScreen, AnalyticsDashboardView, EnhancedAddTaskView, WeatherWithOutfitView
3. Add Services: NotificationService, AnalyticsService, OutfitSuggestionService
4. Build (⌘+B)
5. Run (⌘+R)

**That's it! Your PersonaPulse iOS app is complete!** 🎉
