-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create locations table
CREATE TABLE IF NOT EXISTS locations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR NOT NULL,
    latitude DECIMAL NOT NULL,
    longitude DECIMAL NOT NULL,
    address TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Create knowledge_chunks table
CREATE TABLE IF NOT EXISTS knowledge_chunks (
    id BIGSERIAL PRIMARY KEY,
    content TEXT NOT NULL,
    embedding VECTOR(1536),
    location_id BIGINT NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
    source VARCHAR,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Create HNSW index for vector search
CREATE INDEX IF NOT EXISTS index_knowledge_chunks_on_embedding ON knowledge_chunks 
    USING hnsw (embedding vector_cosine_ops);

-- Create GIN index for metadata
CREATE INDEX IF NOT EXISTS index_knowledge_chunks_on_metadata ON knowledge_chunks 
    USING gin (metadata);

-- Create schema_migrations table for Rails
CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR NOT NULL PRIMARY KEY
);

-- Insert migration versions
INSERT INTO schema_migrations (version) VALUES 
    ('20260219012440'),
    ('20260219012457')
ON CONFLICT DO NOTHING;
