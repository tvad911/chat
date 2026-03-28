package ports

import "context"

// PubSub handles cross-node message routing (Redis Pub/Sub).
// When running multiple server nodes, messages arriving at node A for a user
// connected to node B are published to Redis and consumed by node B.
type PubSub interface {
	// Publish sends a message to a channel.
	Publish(ctx context.Context, channel string, payload []byte) error

	// Subscribe listens for messages on a channel. The handler is called for each message.
	// Returns a cancel function to stop the subscription.
	Subscribe(ctx context.Context, channel string, handler func(payload []byte)) (cancel func(), err error)
}
