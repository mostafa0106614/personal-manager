# Personal Manager – TODO List

## 1. HomePage
- [x] Create HomePage as StatefulWidget.
- [x] Create Scaffold and AppBar.
- [x] Add BottomNavigationBar (Home / Tasks / Profile).
- [x] Implement tab switching.
- [x] Display the correct AppBar title.
- [x] Preserve page states using IndexedStack.
- [x] Share the tasks list between pages.
- [ ] Test data updates between pages.

## 2. HomeContent
### UI Design
- [x] Create welcome section.
- [x] Display user's name.
- [x] Create task statistics section.
- [x] Display total, completed, and active tasks.

### Recent Tasks
- [x] Display the latest 3 tasks.
- [x] Show task title, priority, and date.
- [x] Show task completion status.
- [x] Add completion checkbox.
- [ ] Handle empty recent tasks state.
- [ ] Ensure task updates reflect between HomeContent and TasksPage.

### Quick Actions
- [x] Add View All button.
- [ ] Add quick button to create a task (Optional).

### Responsive Design
- [ ] Test on different screen sizes.

## 3. TasksPage
- [x] Display tasks.
- [x] Add new tasks.
- [x] Delete tasks.
- [x] Add Undo action after deletion.
- [x] Toggle task completion.
- [x] Filter tasks (All / Active / Completed).
- [x] Handle empty states.
- [ ] Review and improve final UI.
- [ ] Test responsive layout.

## 4. AddTaskPage
- [x] Create task form.
- [x] Validate title and description.
- [x] Select task date.
- [x] Select task priority.
- [x] Save new tasks.
- [x] Edit existing tasks.
- [x] Load existing task data when editing.
- [ ] Review final UI.

## 5. TaskDetailsPage
- [x] Create Task Details page.
- [x] Display task information.
- [x] Display completion status and priority.
- [x] Add Mark as Completed / Active button.
- [x] Add Edit button.
- [x] Navigate from TasksPage.
- [x] Navigate from HomeContent.
- [x] Refresh details after editing.

## 6. ProfilePage
- [x] Create ProfilePage.
- [x] Display profile image.
- [x] Display username and email.
- [x] Display user information (Age / Gender).
- [x] Style user information inside Card.
- [x] Add shadow to Card.
- [x] Make page scrollable.
- [x] Add fixed Logout button.
- [x] Implement Logout functionality.
- [ ] Test responsive layout.

## 7. Final Testing
- [ ] Test navigation between all pages.
- [ ] Test adding, editing, and deleting tasks.
- [ ] Test task completion from different pages.
- [ ] Test statistics updates.
- [ ] Test Logout and back navigation.
- [ ] Test different screen sizes.
- [ ] Test on a real Android device.

## 8. Data Persistence (Future Task)
- [ ] Choose a local storage solution.
- [ ] Save tasks permanently.
- [ ] Load saved tasks when the app starts.
- [ ] Save user data.
- [ ] Test data persistence after closing the app.