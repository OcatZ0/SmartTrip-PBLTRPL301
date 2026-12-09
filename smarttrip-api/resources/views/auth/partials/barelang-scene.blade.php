{{-- Barelang bridge at dusk, the same scene as the mobile login. Layers further away move less. --}}
<svg viewBox="0 0 1440 600" preserveAspectRatio="xMidYMax slice" aria-hidden="true" class="auth-scene absolute inset-0 h-full w-full">
    <defs>
        <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0a2440"/><stop offset="0.55" stop-color="#16476d"/><stop offset="1" stop-color="#4f8fb8"/></linearGradient>
        <radialGradient id="glow" cx="1240" cy="440" r="520" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#f6b03c" stop-opacity="0.55"/><stop offset="1" stop-color="#f6b03c" stop-opacity="0"/></radialGradient>
        <linearGradient id="sea" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#16476d"/><stop offset="1" stop-color="#0a2440"/></linearGradient>
    </defs>
    <rect width="1440" height="440" fill="url(#sky)"/>
    <g class="auth-layer" style="--depth: 4; --depth-y: 4">
        @foreach ([[90, 60], [230, 140], [340, 40], [520, 110], [610, 30], [760, 150], [880, 70], [1060, 50], [1150, 130], [1330, 80], [1390, 190], [40, 210], [680, 230], [960, 210]] as [$starX, $starY])
            <circle class="auth-star" style="--d: {{ $loop->index }}" cx="{{ $starX }}" cy="{{ $starY }}" r="{{ $loop->index % 3 === 0 ? 1.6 : 1.1 }}" fill="#ffffff"/>
        @endforeach
    </g>
    <g class="auth-layer" style="--depth: 6">
        <g class="auth-sun-rise"><g class="auth-sun-set"><g class="auth-sun-drift">
            <rect class="auth-glow" width="1440" height="440" fill="url(#glow)"/>
            <circle cx="1240" cy="440" r="70" fill="#f6b03c"/>
        </g></g></g>
    </g>
    <g class="auth-layer" style="--depth: 10">
        <path d="M-60 440 V420 L0 420 Q120 400 240 414 Q360 398 480 418 Q600 404 720 424 Q780 432 840 440 Z" fill="#16476d" opacity="0.85"/>
    </g>
    <rect y="440" width="1440" height="160" fill="url(#sea)"/>
    <g class="auth-layer" style="--depth: 10">
        <g fill="#f6b03c">
            <rect class="auth-ripple" style="--d: 0" x="1150" y="452" width="180" height="5" rx="2.5" opacity="0.7"/>
            <rect class="auth-ripple" style="--d: 1" x="1180" y="468" width="120" height="5" rx="2.5" opacity="0.5"/>
            <rect class="auth-ripple" style="--d: 2" x="1205" y="484" width="70" height="5" rx="2.5" opacity="0.35"/>
        </g>
    </g>
    <g class="auth-layer" style="--depth: 16">
        <g fill="#0a2440"><rect x="-40" y="372" width="1520" height="10"/><rect x="160" y="382" width="12" height="58"/><rect x="706" y="382" width="12" height="58"/><rect x="1240" y="382" width="12" height="58"/><rect x="404" y="150" width="16" height="290"/><rect x="1004" y="150" width="16" height="290"/></g>
        {{-- Twelve cables per tower, nearest first, so they draw outward from the tower. --}}
        <g stroke="#0a2440" stroke-width="2" fill="none">
            @foreach ([412, 1012] as $towerX)
                @for ($k = 1; $k <= 6; $k++)
                    <path class="auth-cable" style="--i: {{ ($k - 1) * 2 }}" pathLength="1" d="M{{ $towerX }} 175L{{ $towerX - 48 * $k }} 372"/>
                    <path class="auth-cable" style="--i: {{ ($k - 1) * 2 + 1 }}" pathLength="1" d="M{{ $towerX }} 175L{{ $towerX + 48 * $k }} 372"/>
                @endfor
            @endforeach
        </g>
    </g>
</svg>
