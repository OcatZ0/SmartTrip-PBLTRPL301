<?php

namespace Tests\Feature;

use App\Services\ApiUsage;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class ApiUsageTest extends TestCase
{
    public function test_each_provider_count_starts_again_at_midnight_in_its_own_time_zone(): void
    {
        // 23:30 in Los Angeles is 07:30 the next day in UTC.
        $this->travelTo(Carbon::parse('2026-12-07 23:30', 'America/Los_Angeles'));
        ApiUsage::record(ApiUsage::GEMINI);
        ApiUsage::record(ApiUsage::OPENROUTESERVICE);

        $this->travel(1)->hours();

        $this->assertSame(0, ApiUsage::today(ApiUsage::GEMINI));
        $this->assertSame(1, ApiUsage::today(ApiUsage::OPENROUTESERVICE));
    }
}
