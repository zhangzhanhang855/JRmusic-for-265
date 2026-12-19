using Toybox.Application;
using Toybox.Lang;
using Toybox.Media;
using Toybox.WatchUi;

class JRmusicApp extends Application.AudioContentProviderApp {

    private var _delegate as JRmusicContentDelegate;

    function initialize() {
        AudioContentProviderApp.initialize();
        _delegate = new JRmusicContentDelegate();
    }

    function getDelegate() as JRmusicContentDelegate {
        return _delegate;
    }

    function getContentDelegate(arg as Application.PersistableType) as Media.ContentDelegate {
        return _delegate;
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new JRmusicMenuView();
        var delegate = new JRmusicMenuDelegate(view);
        return [view, delegate];
    }
}
