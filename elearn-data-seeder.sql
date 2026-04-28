-- =====================================================
-- CLEAN
-- =====================================================
TRUNCATE TABLE question_choices, questions, tests, exercise_choices, exercises, topic_vocabularies, vocabularies, topics RESTART IDENTITY CASCADE;

-- =====================================================
-- 1. TOPICS
-- =====================================================
INSERT INTO topics (name, description, created_at, updated_at) VALUES
('Technology', 'Tech vocabulary', NOW(), NOW()),
('Education', 'Education vocabulary', NOW(), NOW()),
('Health', 'Health vocabulary', NOW(), NOW()),
('Travel', 'Travel vocabulary', NOW(), NOW()),
('Food', 'Food vocabulary', NOW(), NOW());

-- =====================================================
-- 2. VOCABULARIES (25)
-- =====================================================
INSERT INTO vocabularies (word, meaning, part_of_speech, level, created_at, updated_at) VALUES
('Smartphone','Điện thoại thông minh','Noun','A1',NOW(),NOW()),
('Download','Tải xuống','Verb','A1',NOW(),NOW()),
('Internet','Mạng toàn cầu','Noun','A1',NOW(),NOW()),
('Laptop','Máy tính xách tay','Noun','A1',NOW(),NOW()),
('Software','Phần mềm','Noun','A1',NOW(),NOW()),

('Teacher','Giáo viên','Noun','A1',NOW(),NOW()),
('Student','Học sinh','Noun','A1',NOW(),NOW()),
('School','Trường học','Noun','A1',NOW(),NOW()),
('Homework','Bài tập','Noun','A1',NOW(),NOW()),
('Lesson','Bài học','Noun','A1',NOW(),NOW()),

('Doctor','Bác sĩ','Noun','A1',NOW(),NOW()),
('Hospital','Bệnh viện','Noun','A1',NOW(),NOW()),
('Medicine','Thuốc','Noun','A1',NOW(),NOW()),
('Exercise','Tập thể dục','Verb','A1',NOW(),NOW()),
('Healthy','Khỏe mạnh','Adj','A1',NOW(),NOW()),

('Airport','Sân bay','Noun','A1',NOW(),NOW()),
('Hotel','Khách sạn','Noun','A1',NOW(),NOW()),
('Ticket','Vé','Noun','A1',NOW(),NOW()),
('Travel','Du lịch','Verb','A1',NOW(),NOW()),
('Luggage','Hành lý','Noun','A1',NOW(),NOW()),

('Rice','Cơm','Noun','A1',NOW(),NOW()),
('Bread','Bánh mì','Noun','A1',NOW(),NOW()),
('Water','Nước','Noun','A1',NOW(),NOW()),
('Eat','Ăn','Verb','A1',NOW(),NOW()),
('Drink','Uống','Verb','A1',NOW(),NOW());

-- =====================================================
-- 3. MAP TOPIC - VOCAB
-- =====================================================
INSERT INTO topic_vocabularies (topic_id, vocabulary_id)
SELECT t.id, v.id
FROM topics t, vocabularies v
WHERE
(t.name='Technology' AND v.word IN ('Smartphone','Download','Internet','Laptop','Software')) OR
(t.name='Education' AND v.word IN ('Teacher','Student','School','Homework','Lesson')) OR
(t.name='Health' AND v.word IN ('Doctor','Hospital','Medicine','Exercise','Healthy')) OR
(t.name='Travel' AND v.word IN ('Airport','Hotel','Ticket','Travel','Luggage')) OR
(t.name='Food' AND v.word IN ('Rice','Bread','Water','Eat','Drink'));

-- =====================================================
-- 4. EXERCISES (AUTO FROM VOCAB)
-- =====================================================

-- CHOOSE_MEANING
INSERT INTO exercises (exercise_type, question, vocabulary_id, created_at, updated_at)
SELECT 
    'CHOOSE_MEANING',
    'What is the meaning of "' || word || '"?',
    id,
    NOW(),
    NOW()
FROM vocabularies;

-- LISTEN_AND_TYPE
INSERT INTO exercises (exercise_type, question, vocabulary_id, created_at, updated_at)
SELECT 
    'LISTEN_AND_TYPE',
    'Listen and type the word',
    id,
    NOW(),
    NOW()
FROM vocabularies;

-- =====================================================
-- 5. EXERCISE_CHOICES
-- =====================================================

-- đáp án đúng
INSERT INTO exercise_choices (content, is_correct, exercise_id, created_at, updated_at)
SELECT v.meaning, true, e.id, NOW(), NOW()
FROM exercises e
JOIN vocabularies v ON v.id = e.vocabulary_id
WHERE e.exercise_type = 'CHOOSE_MEANING';

-- đáp án sai (random 2 nghĩa khác)
INSERT INTO exercise_choices (content, is_correct, exercise_id, created_at, updated_at)
SELECT v2.meaning, false, e.id, NOW(), NOW()
FROM exercises e
JOIN vocabularies v1 ON v1.id = e.vocabulary_id
JOIN LATERAL (
    SELECT meaning FROM vocabularies 
    WHERE id <> v1.id
    ORDER BY random()
    LIMIT 2
) v2 ON true
WHERE e.exercise_type = 'CHOOSE_MEANING';

-- LISTEN TYPE
INSERT INTO exercise_choices (content, is_correct, exercise_id, created_at, updated_at)
SELECT v.word, true, e.id, NOW(), NOW()
FROM exercises e
JOIN vocabularies v ON v.id = e.vocabulary_id
WHERE e.exercise_type = 'LISTEN_AND_TYPE';

-- =====================================================
-- 6. TESTS
-- =====================================================
INSERT INTO tests (title, description, difficulty_level, topic_id, created_at, updated_at)
SELECT name || ' Test', 'Basic ' || name || ' test', 'Easy', id, NOW(), NOW()
FROM topics;

-- =====================================================
-- 7. QUESTIONS
-- =====================================================

-- MULTIPLE CHOICE
INSERT INTO questions (content, question_type, test_id, created_at, updated_at)
SELECT 'Choose correct word', 'MULTIPLE_CHOICE', id, NOW(), NOW()
FROM tests;

-- FILL
INSERT INTO questions (content, question_type, correct_answer_text, test_id, created_at, updated_at)
SELECT 'I ______ every day.', 'FILL_IN_BLANK', 'eat', id, NOW(), NOW()
FROM tests;

-- WORD ORDER
INSERT INTO questions (content, question_type, correct_answer_text, test_id, created_at, updated_at)
SELECT 
    'Arrange the sentence',
    'WORD_ORDER',
    CASE 
        WHEN t.title LIKE 'Technology%' THEN 'I use my smartphone every day.'
        WHEN t.title LIKE 'Education%' THEN 'I study at school every day.'
        WHEN t.title LIKE 'Health%' THEN 'I exercise to stay healthy.'
        WHEN t.title LIKE 'Travel%' THEN 'I travel by plane every year.'
        WHEN t.title LIKE 'Food%' THEN 'I eat rice every day.'
    END,
    t.id,
    NOW(),
    NOW()
FROM tests t;

-- REWRITE
INSERT INTO questions (content, question_type, correct_answer_text, test_id, created_at, updated_at)
SELECT 'Rewrite: Food is eaten by me.', 'REWRITE_SENTENCE', 'I eat food.', id, NOW(), NOW()
FROM tests;

-- =====================================================
-- 8. QUESTION_CHOICES (MC)
-- =====================================================
INSERT INTO question_choices (text_content, is_correct, question_id, created_at, updated_at)
SELECT 'Smartphone', true, q.id, NOW(), NOW()
FROM questions q WHERE q.question_type='MULTIPLE_CHOICE';

INSERT INTO question_choices (text_content, is_correct, question_id, created_at, updated_at)
SELECT 'Teacher', false, q.id, NOW(), NOW()
FROM questions q WHERE q.question_type='MULTIPLE_CHOICE';

INSERT INTO question_choices (text_content, is_correct, question_id, created_at, updated_at)
SELECT 'Rice', false, q.id, NOW(), NOW()
FROM questions q WHERE q.question_type='MULTIPLE_CHOICE';

-- =====================================================
-- 9. WORD ORDER (SHUFFLE CHUẨN)
-- =====================================================
INSERT INTO question_choices (text_content, is_correct, question_id, created_at, updated_at)
SELECT 
    word,
    false,
    q.id,
    NOW(),
    NOW()
FROM questions q
CROSS JOIN LATERAL (
    SELECT word
    FROM unnest(string_to_array(q.correct_answer_text, ' ')) AS word
    ORDER BY md5(random()::text)
) t
WHERE q.question_type = 'WORD_ORDER';