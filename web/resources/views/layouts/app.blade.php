<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'PythonIDE')</title>
    <link rel="icon" href="{{ asset('favicon.ico') }}">
    <script>
        // Apply the saved colour theme before the page is drawn.
        try { document.documentElement.dataset.theme = localStorage.getItem('pythonide.theme') || 'light'; } catch (e) {}
    </script>
    <link rel="stylesheet" href="{{ asset('css/app.css') }}?v={{ @filemtime(public_path('css/app.css')) }}">
    @stack('head')
</head>
<body class="@yield('body_class')">
<header class="site-header">
    <a class="brand" href="{{ url('/') }}"><span class="logo">Py</span> PythonIDE</a>
    <nav>
        <a href="{{ route('ide') }}" @class(['active' => request()->routeIs('ide')])>Editor</a>
        @auth
            <a href="{{ route('programs') }}" @class(['active' => request()->routeIs('programs')])>My programs</a>
            @if (auth()->user()->isTeacher())
                <a href="{{ route('classes.index') }}" @class(['active' => request()->is('classes*', 'students*')])>Classes</a>
                @if (auth()->user()->is_admin)
                    <a href="{{ route('teachers') }}" @class(['active' => request()->routeIs('teachers')])>Teachers</a>
                @endif
            @endif
        @endauth
    </nav>
    <div class="who">
        <button type="button" class="theme-toggle" id="theme-toggle" aria-pressed="false" title="Switch to dark mode">
            <svg class="moon" viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="currentColor" d="M21 14.5A9 9 0 0 1 9.5 3a.6.6 0 0 0-.8-.7A10 10 0 1 0 21.7 15.3a.6.6 0 0 0-.7-.8z"/></svg>
            <svg class="sun" viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><circle cx="12" cy="12" r="4.5" fill="currentColor"/><g stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M12 1.5v2.5M12 20v2.5M1.5 12H4M20 12h2.5M4.6 4.6l1.8 1.8M17.6 17.6l1.8 1.8M4.6 19.4l1.8-1.8M17.6 6.4l1.8-1.8"/></g></svg>
            <span class="theme-toggle-label">Dark</span>
        </button>
        @auth
            <a href="{{ route('account') }}" title="Account" class="me">{{ auth()->user()->name }}</a>
            <form method="post" action="{{ route('logout') }}">@csrf<button class="link">Log out</button></form>
        @else
            <a href="{{ route('login') }}">Log in</a>
        @endauth
    </div>
</header>
<script>
    // Header button: switch between light and dark colours on every page.
    (function () {
        var button = document.getElementById('theme-toggle');
        var label = button.querySelector('.theme-toggle-label');
        function current() { return document.documentElement.dataset.theme || 'light'; }
        function show() {
            var dark = current() === 'dark';
            button.setAttribute('aria-pressed', dark ? 'true' : 'false');
            button.title = dark ? 'Switch to light mode' : 'Switch to dark mode';
            label.textContent = dark ? 'Light' : 'Dark';
        }
        button.addEventListener('click', function () {
            var next = current() === 'dark' ? 'light' : 'dark';
            if (window.PythonIDE && window.PythonIDE.setTheme) {
                window.PythonIDE.setTheme(next); // the editor also resizes code for the theme
            } else {
                document.documentElement.dataset.theme = next;
                try { localStorage.setItem('pythonide.theme', next); } catch (e) {}
            }
            show();
        });
        window.addEventListener('pythonide:theme', show); // F9 or the View menu in the editor
        show();
    })();
</script>
@hasSection('full')
    @yield('full')
@else
    <main class="page">
        @if (session('status'))<div class="flash ok">{{ session('status') }}</div>@endif
        @if ($errors->any())
            <div class="flash bad">@foreach ($errors->all() as $e)<div>{{ $e }}</div>@endforeach</div>
        @endif
        @include('partials.new-logins')
        @yield('content')
    </main>
@endif
@stack('scripts')
</body>
</html>
