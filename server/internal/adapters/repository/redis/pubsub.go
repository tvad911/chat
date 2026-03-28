package redis

import (
	"context"

	goredis "github.com/redis/go-redis/v9"
)

// PubSub implements ports.PubSub backed by Redis Pub/Sub.
type PubSub struct {
	client *Client
}

// NewPubSub creates a new Redis-backed pub/sub manager.
func NewPubSub(client *Client) *PubSub {
	return &PubSub{client: client}
}

func (p *PubSub) Publish(ctx context.Context, channel string, payload []byte) error {
	return p.client.RDB.Publish(ctx, channel, payload).Err()
}

func (p *PubSub) Subscribe(ctx context.Context, channel string, handler func(payload []byte)) (cancel func(), err error) {
	sub := p.client.RDB.Subscribe(ctx, channel)

	// Wait for confirmation that subscription is created
	if _, err := sub.Receive(ctx); err != nil {
		return nil, err
	}

	ch := sub.Channel()
	done := make(chan struct{})

	go func() {
		for {
			select {
			case msg, ok := <-ch:
				if !ok {
					return
				}
				handler([]byte(msg.Payload))
			case <-done:
				return
			}
		}
	}()

	cancelFn := func() {
		close(done)
		_ = sub.Close()
	}

	// Ensure the compiler knows we use goredis
	_ = (*goredis.Client)(nil)

	return cancelFn, nil
}
