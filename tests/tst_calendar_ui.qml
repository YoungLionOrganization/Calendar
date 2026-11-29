// YoungLion Calendar
// SPDX-License-Identifier: GPL-3.0-only
import QtQuick
import QtTest
import Calendar
import "../CalendarContent" as Ui
import "../CalendarContent/Settings" as Settings
import "../CalendarContent/Views" as Views

Item {
    id: window
    width: 1000
    height: 760
    Ui.Main { id: calendar }
    Component { id: preferences; Settings.Preferences {} }
    Views.CalendarDayItem { id: sample; width: 56; height: 56; today: true; selected: true }
    TestCase {
        name: "CalendarUi"
        when: windowShown

        function test_appearancePreferences() {
            let settings = preferences.createObject(window);
            settings.accent = "rose";
            settings.todayStyle = "outline";
            settings.highlightWeekends = false;
            settings.showAdjacentDays = false;
            compare(Constants.accent, "rose");
            compare(Constants.primary, Constants.accentColor("rose"));
            compare(sample.color, Constants.calendarDaySelected);
            compare(sample.border.color, Constants.calendarTodayBorder);
            settings.disk.sync();
            settings.destroy();
            wait(0);
            settings = preferences.createObject(window);
            compare(settings.accent, "rose");
            compare(settings.todayStyle, "outline");
            compare(settings.highlightWeekends, false);
            compare(settings.showAdjacentDays, false);
            settings.reset();
            compare(settings.todayStyle, "badge");
            compare(settings.highlightWeekends, true);
            compare(settings.showAdjacentDays, true);
            settings.destroy();
        }

        function test_layoutAndNavigation() {
            for (const width of [390, 800, 1200]) {
                window.width = width;
                compare(calendar.sidebar, width >= 600);
                for (const view of ["year", "month", "week", "agenda"]) {
                    calendar.showView(view);
                    compare(calendar.currentView, view);
                    wait(10);
                }
            }
            calendar.showView("month");
            calendar.setDate(2026, 11, 31);
            calendar.changeMonth(1);
            compare(calendar.selectedYear, 2027);
            compare(calendar.selectedMonth, 1);
            calendar.openNew(calendar.selectedDate);
            compare(calendar.pageMode, "editor");
            const event = calendar.editorRecord;
            event.title = "Test event";
            calendar.saveRecord(event);
            compare(calendar.pageMode, "");
            calendar.showEvents();
            compare(calendar.pageMode, "search");
            calendar.pageMode = "settings";
            wait(100);
        }

        function test_settingsFitAtLargeTextSize() {
            const oldLanguage = Qt.uiLanguage;
            const oldScale = Constants.uiScale;
            window.width = 320;
            Constants.uiScale = 1.5;
            Qt.uiLanguage = "tr_TR";
            calendar.pageMode = "settings";
            tryVerify(() => !!findChild(calendar, "settingsForm"));
            const form = findChild(calendar, "settingsForm");
            wait(50);
            for (const control of form.children) {
                if (control.visible)
                    verify(control.x + control.width <= form.width + 1, String(control));
            }
            Constants.uiScale = oldScale;
            Qt.uiLanguage = oldLanguage;
            window.width = 1000;
            calendar.pageMode = "";
        }
    }
}
