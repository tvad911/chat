package logger

import (
	"os"

	"github.com/rs/zerolog"
)

// Logger wraps zerolog for structured logging.
type Logger struct {
	zl zerolog.Logger
}

// New creates a new Logger.
// env: "development" uses human-readable console output; "production" uses JSON.
func New(env string) *Logger {
	var zl zerolog.Logger

	if env == "development" {
		zl = zerolog.New(zerolog.ConsoleWriter{Out: os.Stdout}).
			With().Timestamp().Caller().Logger()
	} else {
		zl = zerolog.New(os.Stdout).
			With().Timestamp().Logger()
	}

	return &Logger{zl: zl}
}

// Info logs an informational message.
func (l *Logger) Info(msg string, args ...interface{}) {
	event := l.zl.Info()
	l.addFields(event, args...)
	event.Msg(msg)
}

// Debug logs a debug message.
func (l *Logger) Debug(msg string, args ...interface{}) {
	event := l.zl.Debug()
	l.addFields(event, args...)
	event.Msg(msg)
}

// Warn logs a warning message.
func (l *Logger) Warn(msg string, args ...interface{}) {
	event := l.zl.Warn()
	l.addFields(event, args...)
	event.Msg(msg)
}

// Error logs an error message.
func (l *Logger) Error(msg string, args ...interface{}) {
	event := l.zl.Error()
	l.addFields(event, args...)
	event.Msg(msg)
}

// Fatal logs a fatal message and exits the process.
func (l *Logger) Fatal(msg string, args ...interface{}) {
	event := l.zl.Fatal()
	l.addFields(event, args...)
	event.Msg(msg)
}

// addFields adds key-value pairs to a log event.
// args should be pairs: key1, value1, key2, value2, ...
func (l *Logger) addFields(event *zerolog.Event, args ...interface{}) {
	for i := 0; i+1 < len(args); i += 2 {
		key, ok := args[i].(string)
		if !ok {
			continue
		}
		event.Interface(key, args[i+1])
	}
}
