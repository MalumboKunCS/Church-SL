-- Church Sabbath School Lessons App Database Schema
-- This file contains the SQL schema for setting up the Supabase database

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT,
    email TEXT UNIQUE,
    phone TEXT,
    downloaded_lessons TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_login_at TIMESTAMP WITH TIME ZONE,
    is_anonymous BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create lessons table
CREATE TABLE IF NOT EXISTS lessons (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    author TEXT NOT NULL,
    date DATE NOT NULL,
    scripture_references TEXT[] DEFAULT '{}',
    image_url TEXT,
    book TEXT,
    topic TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create notes table
CREATE TABLE IF NOT EXISTS notes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    verse_reference TEXT,
    start_offset INTEGER,
    end_offset INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_synced BOOLEAN DEFAULT TRUE
);

-- Create highlights table
CREATE TABLE IF NOT EXISTS highlights (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    text TEXT NOT NULL,
    start_offset INTEGER NOT NULL,
    end_offset INTEGER NOT NULL,
    color TEXT NOT NULL DEFAULT 'yellow',
    verse_reference TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_synced BOOLEAN DEFAULT TRUE
);

-- Create downloads table for tracking downloaded lessons
CREATE TABLE IF NOT EXISTS downloads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    downloaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, lesson_id)
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_lessons_date ON lessons(date DESC);
CREATE INDEX IF NOT EXISTS idx_lessons_book ON lessons(book);
CREATE INDEX IF NOT EXISTS idx_lessons_topic ON lessons(topic);
CREATE INDEX IF NOT EXISTS idx_notes_user_id ON notes(user_id);
CREATE INDEX IF NOT EXISTS idx_notes_lesson_id ON notes(lesson_id);
CREATE INDEX IF NOT EXISTS idx_highlights_user_id ON highlights(user_id);
CREATE INDEX IF NOT EXISTS idx_highlights_lesson_id ON highlights(lesson_id);
CREATE INDEX IF NOT EXISTS idx_downloads_user_id ON downloads(user_id);
CREATE INDEX IF NOT EXISTS idx_downloads_lesson_id ON downloads(lesson_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_lessons_updated_at BEFORE UPDATE ON lessons
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_notes_updated_at BEFORE UPDATE ON notes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_highlights_updated_at BEFORE UPDATE ON highlights
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data
INSERT INTO lessons (title, content, author, date, scripture_references, book, topic) VALUES
(
    'The Beginning of the Gospel',
    'The book of Mark opens with a powerful declaration: "The beginning of the gospel of Jesus Christ, the Son of God" (Mark 1:1). This verse sets the tone for the entire Gospel, emphasizing that what follows is not just a historical account, but the very foundation of the good news that would transform the world.

    Mark wastes no time in establishing Jesus'' identity and mission. He immediately introduces John the Baptist as the forerunner, fulfilling the prophecy of Isaiah about preparing the way for the Lord. The baptism of Jesus and His temptation in the wilderness further establish His divine nature and His commitment to God''s will.

    This lesson explores how Mark''s Gospel presents Jesus as both fully divine and fully human, and how this understanding shapes our faith today. We will examine the significance of Jesus'' baptism, His temptation, and His early ministry in Galilee.

    Key themes include:
    - The divinity of Christ
    - The humanity of Christ
    - The call to discipleship
    - The urgency of the Gospel message

    As we study this lesson, let us consider how we can apply these truths to our daily walk with Christ and our witness to others.',
    'Pastor John Smith',
    '2024-01-07',
    ARRAY['Mark 1:1-13', 'Isaiah 40:3', 'Malachi 3:1'],
    'Mark',
    'The Gospel of Mark'
),
(
    'The Call to Discipleship',
    'In Mark 1:14-20, we see Jesus beginning His public ministry with a simple yet profound call: "Follow me, and I will make you become fishers of men" (Mark 1:17). This call to Simon, Andrew, James, and John represents more than just an invitation to become students; it is a call to transformation and mission.

    The immediate response of these fishermen to leave their nets and follow Jesus demonstrates the compelling nature of His call. They recognized something extraordinary in Jesus that made them willing to abandon their livelihood and security to follow Him.

    This lesson examines the nature of discipleship as presented in Mark''s Gospel. We will explore what it means to follow Jesus, the cost of discipleship, and the transformation that occurs when we answer His call.

    Key themes include:
    - The nature of Jesus'' call
    - The response of the disciples
    - The cost of following Christ
    - The mission of discipleship

    As we study this passage, let us reflect on our own response to Jesus'' call and how we can be more faithful disciples in our daily lives.',
    'Pastor John Smith',
    '2024-01-14',
    ARRAY['Mark 1:14-20', 'Matthew 4:18-22', 'Luke 5:1-11'],
    'Mark',
    'The Gospel of Mark'
),
(
    'Jesus'' Authority in Teaching and Healing',
    'Mark 1:21-34 presents a powerful demonstration of Jesus'' authority in both teaching and healing. The people were astonished at His teaching because "He taught them as one having authority, and not as the scribes" (Mark 1:22). This authority was further demonstrated through His power over demons and His healing ministry.

    The healing of the man with an unclean spirit in the synagogue and the healing of Simon''s mother-in-law show that Jesus'' authority extends to both the spiritual and physical realms. His power over demons reveals His divine nature, while His compassion in healing shows His love for humanity.

    This lesson explores the significance of Jesus'' authority and how it relates to our understanding of His identity and mission. We will examine the response of the people to Jesus'' ministry and what it teaches us about faith and discipleship.

    Key themes include:
    - The authority of Jesus'' teaching
    - The power of Jesus over evil
    - The compassion of Jesus in healing
    - The response of faith

    As we study this passage, let us consider how Jesus'' authority impacts our lives and how we can respond to His call with faith and obedience.',
    'Pastor John Smith',
    '2024-01-21',
    ARRAY['Mark 1:21-34', 'Luke 4:31-41', 'Matthew 8:14-17'],
    'Mark',
    'The Gospel of Mark'
);

-- Create RLS (Row Level Security) policies
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE highlights ENABLE ROW LEVEL SECURITY;
ALTER TABLE downloads ENABLE ROW LEVEL SECURITY;

-- Users can only access their own data
CREATE POLICY "Users can view own profile" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Lessons are publicly readable
CREATE POLICY "Lessons are publicly readable" ON lessons
    FOR SELECT USING (true);

-- Notes are private to the user
CREATE POLICY "Users can view own notes" ON notes
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own notes" ON notes
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own notes" ON notes
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own notes" ON notes
    FOR DELETE USING (auth.uid() = user_id);

-- Highlights are private to the user
CREATE POLICY "Users can view own highlights" ON highlights
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own highlights" ON highlights
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own highlights" ON highlights
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own highlights" ON highlights
    FOR DELETE USING (auth.uid() = user_id);

-- Downloads are private to the user
CREATE POLICY "Users can view own downloads" ON downloads
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own downloads" ON downloads
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own downloads" ON downloads
    FOR DELETE USING (auth.uid() = user_id);
