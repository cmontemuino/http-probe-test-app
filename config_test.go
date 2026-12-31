package main

import (
	"os"
	"strconv"
	"strings"
	"testing"
)

func TestGetEnv(t *testing.T) {
	key := "TEST_ENV_VAR"
	fallback := "fallback"

	t.Run("returns fallback when not set", func(t *testing.T) {
		_ = os.Unsetenv(key)
		val := getEnv(key, fallback)
		if val != fallback {
			t.Errorf("got %v, want %v", val, fallback)
		}
	})

	t.Run("returns value when set", func(t *testing.T) {
		expected := "real-value"
		t.Setenv(key, expected)
		val := getEnv(key, fallback)
		if val != expected {
			t.Errorf("got %v, want %v", val, expected)
		}
	})
}

func TestShutdownTimeoutConfig(t *testing.T) {
	t.Run("default value", func(t *testing.T) {
		_ = os.Unsetenv("SHUTDOWN_TIMEOUT_SECONDS")
		cfg := loadConfig()
		if cfg.ShutdownTimeoutSec != 5 {
			t.Errorf("expected default 5, got %d", cfg.ShutdownTimeoutSec)
		}
	})

	t.Run("custom value", func(t *testing.T) {
		t.Setenv("SHUTDOWN_TIMEOUT_SECONDS", "15")
		cfg := loadConfig()
		if cfg.ShutdownTimeoutSec != 15 {
			t.Errorf("expected 15, got %d", cfg.ShutdownTimeoutSec)
		}
	})
}

func TestShutdownDelayConfig(t *testing.T) {
	for _, tt := range []struct {
		name  string
		value string
		want  int
	}{
		{name: "default value", want: 0},
		{name: "custom value", value: "10", want: 10},
		{name: "explicit zero", value: "0", want: 0},
		{name: "invalid value", value: "not-an-int", want: 0},
	} {
		t.Run(tt.name, func(t *testing.T) {
			t.Setenv("SHUTDOWN_DELAY_SECONDS", tt.value)
			if tt.value == "" {
				if err := os.Unsetenv("SHUTDOWN_DELAY_SECONDS"); err != nil {
					t.Fatal(err)
				}
			}
			cfg := loadConfig()
			if cfg.ShutdownDelaySec != tt.want {
				t.Errorf("expected %d, got %d", tt.want, cfg.ShutdownDelaySec)
			}
		})
	}
}

func TestCrashOnBootConfig(t *testing.T) {
	for _, tt := range []struct {
		name  string
		value string
		want  bool
	}{
		{name: "default value", want: false},
		{name: "true", value: "true", want: true},
		{name: "numeric true", value: "1", want: true},
		{name: "false", value: "false", want: false},
		{name: "invalid value", value: "not-a-bool", want: false},
	} {
		t.Run(tt.name, func(t *testing.T) {
			t.Setenv("CRASH_ON_BOOT", tt.value)
			if tt.value == "" {
				if err := os.Unsetenv("CRASH_ON_BOOT"); err != nil {
					t.Fatal(err)
				}
			}
			cfg := loadConfig()
			if cfg.CrashOnBoot != tt.want {
				t.Errorf("expected %v, got %v", tt.want, cfg.CrashOnBoot)
			}
		})
	}
}

func TestCrashDelayConfig(t *testing.T) {
	t.Run("default value", func(t *testing.T) {
		_ = os.Unsetenv("CRASH_DELAY_SECONDS")
		cfg := loadConfig()
		if cfg.CrashDelaySec != 0 {
			t.Errorf("expected default 0, got %d", cfg.CrashDelaySec)
		}
	})

	t.Run("custom value", func(t *testing.T) {
		t.Setenv("CRASH_DELAY_SECONDS", "60")
		cfg := loadConfig()
		if cfg.CrashDelaySec != 60 {
			t.Errorf("expected 60, got %d", cfg.CrashDelaySec)
		}
	})
}

func TestGetEnvInt(t *testing.T) {
	key := "TEST_ENV_INT"
	fallback := 42

	t.Run("returns fallback when not set", func(t *testing.T) {
		_ = os.Unsetenv(key)
		val := getEnvInt(key, fallback)
		if val != fallback {
			t.Errorf("got %v, want %v", val, fallback)
		}
	})

	t.Run("returns value when set", func(t *testing.T) {
		expected := 123
		t.Setenv(key, "123")
		val := getEnvInt(key, fallback)
		if val != expected {
			t.Errorf("got %v, want %v", val, expected)
		}
	})

	t.Run("returns fallback on invalid int", func(t *testing.T) {
		t.Setenv(key, "not-an-int")
		val := getEnvInt(key, fallback)
		if val != fallback {
			t.Errorf("got %v, want %v", val, fallback)
		}
	})
}

func FuzzGetEnvInt(f *testing.F) {
	for _, seed := range []string{"", "0", "-1", "10", " 5", "9999999999999999999", "abc"} {
		f.Add(seed, 42)
	}

	f.Fuzz(func(t *testing.T, raw string, fallback int) {
		if strings.IndexByte(raw, 0) >= 0 {
			t.Skip("environment values cannot contain NUL")
		}

		const key = "FUZZ_TEST_ENV_INT"
		t.Setenv(key, raw)

		got := getEnvInt(key, fallback)
		want, err := strconv.Atoi(raw)
		if err != nil {
			want = fallback
		}
		if got != want {
			t.Errorf("getEnvInt(%q, %d) = %d, want %d", raw, fallback, got, want)
		}
	})
}
