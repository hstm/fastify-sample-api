import fp from 'fastify-plugin';
import type { FastifyInstance } from 'fastify';

// Standard select pattern - never expose internal IDs
const baseOrderSelect = {
    uuid: true,
    order_id: true,
    total_amount: true,
    order_date: true,
    status: true,
    created_at: true,
    modified_at: true,
} as const;

const orderSelectWithCustomer = {
    ...baseOrderSelect,
    customer_uuid: true,
} as const;

const createOrderService = (fastify: FastifyInstance) => ({
    async getAllOrders() {
        return fastify.prisma.order.findMany({
        orderBy: { created_at: 'desc' },
        take: 100, // Limit to 100 orders
        select: baseOrderSelect,
        });
    },

    async getOrderByUuid(uuid: string) {
        return fastify.prisma.order.findUnique({
        where: { uuid },
        select: baseOrderSelect,
        });
    },

    async getOrdersByCustomerId(customer_uuid: string) {
        return fastify.prisma.order.findMany({
        where: { customer: {
                uuid: customer_uuid
            } 
        },
        orderBy: { created_at: 'desc' },
        take: 100,
        select: orderSelectWithCustomer,
        });
    },
});

export default fp(async (fastify, opts) => {
    fastify.decorate('orderService', createOrderService(fastify));
    });