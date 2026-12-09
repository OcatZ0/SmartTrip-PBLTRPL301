<?php

namespace Tests\Feature;

use Tests\TestCase;

class LandingPageTest extends TestCase
{
    public function test_the_home_page_is_the_landing_page(): void
    {
        $this->get('/')
            ->assertOk()
            ->assertSee('Unduh untuk Android')
            ->assertSee('releases/latest/download/SmartTrip.apk', false)
            ->assertDontSee('href="/admin', false);
    }

    public function test_admin_still_starts_at_admin(): void
    {
        $this->get('/admin')->assertRedirect('/admin/dashboard');
    }

    public function test_the_landing_page_has_every_section(): void
    {
        $this->get('/')
            ->assertSeeInOrder(['Cara kerja', 'Fitur', 'Tampilan aplikasi', 'Tempat ikonik', 'Cara memasang', 'Pertanyaan'])
            ->assertSee('images/landing/itinerary.png', false);
    }

    public function test_the_six_iconic_places_are_shown(): void
    {
        $this->get('/')
            ->assertSeeInOrder([
                'Masjid Agung Batam', 'Kamp Pengungsi Pulau Galang', 'Rumah Adat Limas Potong',
                'Nongsa Point Marina', 'Harbour Bay Seafood', 'Mie Tarempa',
            ])
            ->assertSee('images/landing/places/masjid-agung.jpg', false);
    }
}
