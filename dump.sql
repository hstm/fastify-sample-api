--
-- PostgreSQL database dump
--

\restrict uxpw3hgWxPHWfwU1vltiM5NJ1F3ea3d62L4biI5dbcAf9StgEgVa4edAOVaSMET

-- Dumped from database version 18.0 (Debian 18.0-1.pgdg13+3)
-- Dumped by pg_dump version 18.0 (Debian 18.0-1.pgdg13+3)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: pg_database_owner
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO pg_database_owner;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: pg_database_owner
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: Role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."Role" AS ENUM (
    'CUSTOMER',
    'ADMIN',
    'MODERATOR'
);


ALTER TYPE public."Role" OWNER TO postgres;

--
-- Name: order_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_status_enum AS ENUM (
    'Pending',
    'Processing',
    'Shipped',
    'Completed'
);


ALTER TYPE public.order_status_enum OWNER TO postgres;

--
-- Name: update_modified_at_column(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_modified_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.modified_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_modified_at_column() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public._prisma_migrations OWNER TO postgres;

--
-- Name: category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.category (
    category_id integer NOT NULL,
    description character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    modified_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.category OWNER TO postgres;

--
-- Name: category_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.category_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.category_category_id_seq OWNER TO postgres;

--
-- Name: category_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.category_category_id_seq OWNED BY public.category.category_id;


--
-- Name: customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer (
    customer_no integer NOT NULL,
    name character varying(255) NOT NULL,
    first_name character varying(255) NOT NULL,
    email character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    modified_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    uuid uuid DEFAULT gen_random_uuid(),
    password text NOT NULL,
    role public."Role" DEFAULT 'CUSTOMER'::public."Role" NOT NULL
);


ALTER TABLE public.customer OWNER TO postgres;

--
-- Name: customer_customer_no_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customer_customer_no_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customer_customer_no_seq OWNER TO postgres;

--
-- Name: customer_customer_no_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customer_customer_no_seq OWNED BY public.customer.customer_no;


--
-- Name: order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."order" (
    order_id integer NOT NULL,
    customer_no integer,
    order_date date NOT NULL,
    total_amount numeric(10,2),
    status public.order_status_enum DEFAULT 'Pending'::public.order_status_enum NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    modified_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    uuid uuid DEFAULT gen_random_uuid()
);


ALTER TABLE public."order" OWNER TO postgres;

--
-- Name: order_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_item (
    order_item_id integer NOT NULL,
    order_id integer,
    product_id integer,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    line_total numeric(10,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    uuid uuid DEFAULT gen_random_uuid()
);


ALTER TABLE public.order_item OWNER TO postgres;

--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_item_order_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_item_order_item_id_seq OWNER TO postgres;

--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_item_order_item_id_seq OWNED BY public.order_item.order_item_id;


--
-- Name: order_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_order_id_seq OWNER TO postgres;

--
-- Name: order_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_order_id_seq OWNED BY public."order".order_id;


--
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    product_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    available integer DEFAULT 0 NOT NULL,
    category_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    modified_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    uuid uuid DEFAULT gen_random_uuid()
);


ALTER TABLE public.product OWNER TO postgres;

--
-- Name: product_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.product_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.product_product_id_seq OWNER TO postgres;

--
-- Name: product_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.product_product_id_seq OWNED BY public.product.product_id;


--
-- Name: category category_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category ALTER COLUMN category_id SET DEFAULT nextval('public.category_category_id_seq'::regclass);


--
-- Name: customer customer_no; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer ALTER COLUMN customer_no SET DEFAULT nextval('public.customer_customer_no_seq'::regclass);


--
-- Name: order order_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order" ALTER COLUMN order_id SET DEFAULT nextval('public.order_order_id_seq'::regclass);


--
-- Name: order_item order_item_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item ALTER COLUMN order_item_id SET DEFAULT nextval('public.order_item_order_item_id_seq'::regclass);


--
-- Name: product product_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product ALTER COLUMN product_id SET DEFAULT nextval('public.product_product_id_seq'::regclass);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
882787de-0ea8-454e-8041-cf4a9ca21ac0	b10f5efa83fb44b189cb8d9396c9749b33be0d1410846fbc91cc4428f685677e	2025-09-26 12:20:46.962565+00	0_init		\N	2025-09-26 12:20:46.962565+00	0
2fe68ae4-6907-478c-8b21-2232a2caaeec	69cce6c551607ecbcf3c4d2620647c1a4afd09316e4f390043b748edc766da53	2025-09-29 14:59:22.671902+00	20250929145922_add_attributes_to_customer	\N	\N	2025-09-29 14:59:22.661504+00	1
db8903b7-3d6a-4fa9-ae36-a443bc3418c4	54fc148dbcbc9f918c8b122e71a7e4bab3a831dc07eb605db0b1ee1cfddfa933	2025-09-29 15:32:03.325999+00	20250929153203_make_password_required	\N	\N	2025-09-29 15:32:03.3156+00	1
8fea76a3-6afa-4af6-a99b-21dc69c657f3	37ae188e2aad632e81cccc1480e0f1a601ca50f42c444fb42900974e334fc62f	2025-10-01 10:08:46.059813+00	20251001100812_remove_order_number	\N	\N	2025-10-01 10:08:46.053541+00	1
\.


--
-- Data for Name: category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.category (category_id, description, created_at, modified_at) FROM stdin;
1	Electronics	2025-09-26 12:16:11.538364	2025-09-26 12:16:11.538364
2	Books	2025-09-26 12:16:11.538364	2025-09-26 12:16:11.538364
3	Clothing	2025-09-26 12:16:11.538364	2025-09-26 12:16:11.538364
4	Home & Garden	2025-09-26 12:16:11.538364	2025-09-26 12:16:11.538364
5	Sports	2025-09-26 12:16:11.538364	2025-09-26 12:16:11.538364
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer (customer_no, name, first_name, email, created_at, modified_at, uuid, password, role) FROM stdin;
1	Smith	John	john.smith@email.com	2025-09-26 12:16:11.540721	2025-09-29 15:29:53.417752	3ae3eddc-910c-480f-b0e6-ca133962e9a2	$2a$12$.zKWrQ2cxqFUerz5mWIkuAMSa785VFadYfjGueGv6ri2TRNc/Nm/z	CUSTOMER
2	Johnson	Emma	emma.johnson@email.com	2025-09-26 12:16:11.540721	2025-09-29 15:29:53.417752	4ffaaf61-2281-49ec-a75b-da7d22ea862b	$2a$12$.zKWrQ2cxqFUerz5mWIkuAMSa785VFadYfjGueGv6ri2TRNc/Nm/z	CUSTOMER
3	Brown	Michael	michael.brown@email.com	2025-09-26 12:16:11.540721	2025-09-29 15:29:53.417752	0ea9b70d-fba8-4e34-8a58-d71f48765ae7	$2a$12$.zKWrQ2cxqFUerz5mWIkuAMSa785VFadYfjGueGv6ri2TRNc/Nm/z	CUSTOMER
4	Davis	Sarah	sarah.davis@email.com	2025-09-26 12:16:11.540721	2025-09-29 15:29:53.417752	d7482661-fdef-4f59-8b38-1add1d237593	$2a$12$.zKWrQ2cxqFUerz5mWIkuAMSa785VFadYfjGueGv6ri2TRNc/Nm/z	CUSTOMER
5	Wilson	Robert	robert.wilson@email.com	2025-09-26 12:16:11.540721	2025-09-29 15:29:53.417752	8d6274ac-0ab5-4333-949f-4e4677d75fb1	$2a$12$.zKWrQ2cxqFUerz5mWIkuAMSa785VFadYfjGueGv6ri2TRNc/Nm/z	CUSTOMER
\.


--
-- Data for Name: order; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."order" (order_id, customer_no, order_date, total_amount, status, created_at, modified_at, uuid) FROM stdin;
1	1	2024-09-20	949.98	Completed	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	e6c80f6c-917f-4718-9da7-632daeac4cf5
2	2	2024-09-21	1329.98	Shipped	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	7eb46e7a-0969-40cf-b1d8-56f2351a3fe1
3	1	2024-09-22	159.98	Pending	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	f1cc5015-90a7-4945-999e-5ec0f70746e4
4	3	2024-09-23	79.99	Completed	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	cc1438f2-a8e9-471f-ad55-a03f0069d77b
5	4	2024-09-24	264.97	Processing	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	82708b98-10cf-4951-b3e0-f3d778d3670d
6	5	2024-09-25	199.99	Pending	2025-09-26 12:16:30.097174	2025-09-26 12:19:11.486864	85631dfb-084a-4e59-9da0-b84cf712ba79
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_item (order_item_id, order_id, product_id, quantity, unit_price, line_total, created_at, uuid) FROM stdin;
1	1	1	1	899.99	899.99	2025-09-26 12:16:30.097174	30bbb101-527f-4fc0-bdb5-5d0afda4367e
2	1	3	1	49.99	49.99	2025-09-26 12:16:30.097174	a8c1e410-9d45-4e1b-8cff-d00c0b4b2e18
3	2	2	1	1299.99	1299.99	2025-09-26 12:16:30.097174	95c528f5-6245-43ad-b4e5-948399e73e85
4	2	8	1	29.99	29.99	2025-09-26 12:16:30.097174	650cd9e2-b8e8-4e6e-8ba8-93d8702e08cb
5	3	6	1	129.99	129.99	2025-09-26 12:16:30.097174	4a382383-d19d-4598-82fe-51a56cc1a923
6	3	8	1	29.99	29.99	2025-09-26 12:16:30.097174	82f2bc1e-acf8-492a-984f-3dc4ea19fb88
7	4	4	1	79.99	79.99	2025-09-26 12:16:30.097174	733d7b75-442a-4f83-86c4-68157a7f8220
8	5	5	2	34.99	69.98	2025-09-26 12:16:30.097174	87b554fa-f4b4-4411-ba60-6809d9308e8b
9	5	7	1	199.99	199.99	2025-09-26 12:16:30.097174	ec3f37c3-c996-45f9-8b0c-ba83ec56482a
10	6	7	1	199.99	199.99	2025-09-26 12:16:30.097174	cefb8f41-b1a1-425b-9c6d-73864b06d013
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product (product_id, name, description, price, available, category_id, created_at, modified_at, uuid) FROM stdin;
1	Smartphone Pro	Latest model with advanced camera features	899.99	25	1	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	e1bf6f99-18ec-4972-abf8-db77f8e2ed45
2	Laptop Ultra	15-inch laptop with SSD and 16GB RAM	1299.99	10	1	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	69c4cb5f-65c5-4dae-aeca-b37a2b845b8c
3	Programming Cookbook	Learn coding with practical examples	49.99	100	2	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	0930d4de-71ec-4dff-87fa-14d4c96d21a4
4	Denim Jacket	Classic blue denim jacket, various sizes	79.99	50	3	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	391caa0e-46c8-4a29-819d-17741f2313a5
5	Garden Hose	50ft expandable garden hose with nozzle	34.99	75	4	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	79f160cc-731f-413f-992a-fb2fb5548225
6	Running Shoes	Lightweight running shoes for all terrains	129.99	40	5	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	7f3ebc11-fe55-4490-ad78-ea45c47c28e5
7	Yoga Mat	Non-slip yoga mat with carrying strap	29.99	60	5	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	5ffa0ab8-bccc-45b5-a9a4-3f7bd0d674d9
8	Blender Pro	High-speed blender for smoothies and soups	199.99	30	1	2025-09-26 12:16:11.539457	2025-09-26 12:16:11.539457	2e5b9d17-f88d-4638-933e-fe858fe52235
\.


--
-- Name: category_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.category_category_id_seq', 5, true);


--
-- Name: customer_customer_no_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customer_customer_no_seq', 5, true);


--
-- Name: order_item_order_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_item_order_item_id_seq', 10, true);


--
-- Name: order_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_order_id_seq', 6, true);


--
-- Name: product_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.product_product_id_seq', 8, true);


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: category category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_pkey PRIMARY KEY (category_id);


--
-- Name: customer customer_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_email_key UNIQUE (email);


--
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (customer_no);


--
-- Name: customer customer_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_uuid_key UNIQUE (uuid);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (order_item_id);


--
-- Name: order_item order_item_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_uuid_key UNIQUE (uuid);


--
-- Name: order order_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_pkey PRIMARY KEY (order_id);


--
-- Name: order order_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_uuid_key UNIQUE (uuid);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (product_id);


--
-- Name: product product_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_uuid_key UNIQUE (uuid);


--
-- Name: customer_uuid_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX customer_uuid_idx ON public.customer USING btree (uuid);


--
-- Name: idx_order_customer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_order_customer ON public."order" USING btree (customer_no);


--
-- Name: idx_order_item_order; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_order_item_order ON public.order_item USING btree (order_id);


--
-- Name: idx_order_item_product; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_order_item_product ON public.order_item USING btree (product_id);


--
-- Name: idx_product_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_product_category ON public.product USING btree (category_id);


--
-- Name: order_uuid_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX order_uuid_idx ON public."order" USING btree (uuid);


--
-- Name: product_uuid_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX product_uuid_idx ON public.product USING btree (uuid);


--
-- Name: category update_category_modified_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_category_modified_at BEFORE UPDATE ON public.category FOR EACH ROW EXECUTE FUNCTION public.update_modified_at_column();


--
-- Name: customer update_customer_modified_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_customer_modified_at BEFORE UPDATE ON public.customer FOR EACH ROW EXECUTE FUNCTION public.update_modified_at_column();


--
-- Name: order update_order_modified_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_order_modified_at BEFORE UPDATE ON public."order" FOR EACH ROW EXECUTE FUNCTION public.update_modified_at_column();


--
-- Name: product update_product_modified_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_product_modified_at BEFORE UPDATE ON public.product FOR EACH ROW EXECUTE FUNCTION public.update_modified_at_column();


--
-- Name: order order_customer_no_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_customer_no_fkey FOREIGN KEY (customer_no) REFERENCES public.customer(customer_no);


--
-- Name: order_item order_item_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_order_id_fkey FOREIGN KEY (order_id) REFERENCES public."order"(order_id) ON DELETE CASCADE;


--
-- Name: order_item order_item_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id);


--
-- Name: product product_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.category(category_id);


--
-- PostgreSQL database dump complete
--

\unrestrict uxpw3hgWxPHWfwU1vltiM5NJ1F3ea3d62L4biI5dbcAf9StgEgVa4edAOVaSMET

