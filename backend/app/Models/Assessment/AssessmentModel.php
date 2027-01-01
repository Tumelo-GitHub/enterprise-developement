<?php

namespace App\Models\Assessment;

use CodeIgniter\Model;

enum AssessmentStatus: string
{
    case Draft = 'Draft';
    case InProgress = 'InProgress';
    case Completed = 'Completed';
};


class AssessmentModel extends Model
{
    protected $table = 'assessment_form';
    protected $allowedFields = ['status', 'event_id', 'template_id'];

    public function create(string $event_id)
    {

        $db = db_connect();

        $event_exists = $db->table('assessment_event')
            ->where('id', $event_id)
            ->countAllResults();

        if ($event_exists === 0) {
            return null;
        }

        $event = $this->where('event_id', $event_id)->first();

        if ($event !== null) {
            $id = $event['id'];
        } else {
            $template = $db->table('assessment_template')
                ->where('is_active', 1)
                ->orderBy('id', 'DESC')
                ->get()
                ->getRowArray();

            $id = $this->insert([
                'event_id' => $event_id,
                'template_id' => $template['id']
            ]);
        }

        return $id;
    }

    public function getAll(array $filters = [])
    {

        $this->select('assessment_form.*, smme.id AS smme_id, smme.smme_name AS smme_name')
            ->select("CONCAT_WS(' ', user.first_name,user.last_name) as assessor_name", false)
            ->select('(SELECT COUNT(*) FROM assessment_section s WHERE s.template_id = assessment_form.template_id) AS sections_total', false)
            ->select('(SELECT COUNT(*) FROM assessment_form_section fs  WHERE fs.form_id = assessment_form.id AND fs.is_complete = 1) AS sections_completed', false)
            ->join('assessment_event', 'assessment_event.id = assessment_form.event_id')
            ->join('smme', 'smme.id = assessment_event.smme')
            ->join('user', 'user.id = assessment_form.consultant_id', 'left');

        if (!empty($filters['smme_name'])) {
            $this->like('smme.smme_name', $filters['smme_name']);
        }

        if (!empty($filters['status'])) {
            $this->where('assessment_form.status', $filters['status']);
        }

        if (!empty($filters['assessor_id'])) {
            $this->where('assessment_form.consultant_id', $filters['assessor_id']);
        }

        $page = max(1, (int)($filters['page'] ?? 1));
        $perPage = min(100, max(1, (int) ($filters['per_page'] ?? 100)));

        return $this->orderBy('assessment_form.id', 'DESC')
            ->paginate($perPage, 'default', $page);
    }

    public function getById(string $id)
    {
        return $this->select('assessment_form.*, smme.id AS smme_id, smme.smme_name AS smme_name')
            ->select("CONCAT_WS(' ', user.first_name,user.last_name) as assessor_name", false)
            ->select('(SELECT COUNT(*) FROM assessment_section s WHERE s.template_id = assessment_form.template_id) AS sections_total', false)
            ->select('(SELECT COUNT(*) FROM assessment_form_section fs  WHERE fs.form_id = assessment_form.id AND fs.is_complete = 1) AS sections_completed', false)
            ->join('assessment_event', 'assessment_event.id = assessment_form.event_id')
            ->join('smme', 'smme.id = assessment_event.smme')
            ->join('user', 'user.id = assessment_form.consultant_id', 'left')
            ->where('assessment_form.id', $id)
            ->first();
    }

    public function getSectionSummary(string $id)
    {
        $template = $this
            ->select('template_id')
            ->where('id', $id)
            ->first();

        if ($template === null) {
            return null;
        }

        $sections = $this->db->table('assessment_section')
            ->select('assessment_section.*, assessment_form_section.is_complete')
            ->join(
                'assessment_form_section',
                'assessment_form_section.section_id = assessment_section.id AND assessment_form_section.form_id = ' . (int) $id,
                'left'
            )
            ->where('assessment_section.template_id', $template['template_id'])
            ->orderBy('assessment_section.section_no')
            ->get()
            ->getResultArray();

        return array_map(fn($s) => [
            'key'         => $s['section_key'],
            'number'      => (int) $s['section_no'],
            'title'       => $s['title'],
            'is_complete' => (bool) $s['is_complete'],
        ], $sections);
    }

    public function getSection(string $id, string $key)
    {
        $template = $this
            ->select('template_id')
            ->where('id', $id)
            ->first();

        if ($template === null) {
            return null;
        }

        $section = $this->db->table('assessment_section')
            ->where('template_id', $template['template_id'])
            ->where('section_key', $key)
            ->get()
            ->getRowArray();

        if ($section === null) {
            return null;
        }

        $section['questions'] = $this->db->table('assessment_question')
            ->select('assessment_question.id, assessment_question.code, assessment_question.prompt, assessment_answer.answer')
            ->join('assessment_answer', 'assessment_answer.question_id = assessment_question.id AND assessment_answer.form_id = ' . (int)$id, 'left')
            ->where('assessment_question.section_id', $section['id'])
            ->orderBy('assessment_question.sort_order')
            ->get()
            ->getResultArray();

        foreach (self::SECTION_TABLES[$key] ?? [] as $table) {
            $section[$table] = $this->db->table($table)
                ->where('form_id', $id)
                ->get()
                ->getResultArray();
        }

        $progress = $this->db->table('assessment_form_section')
            ->where('form_id', $id)
            ->where('section_id', $section['id'])
            ->get()
            ->getRowArray();

        $section['is_complete'] = (bool) ($progress['is_complete'] ?? false);
        $section['version'] = (int) ($progress['version'] ?? 1);

        $section['key'] = $section['section_key'];

        unset(
            $section['section_key']
        );


        // text answers: ['code' => 'answer', ...]
        $data = array_column($section['questions'], 'answer', 'code');

        foreach (self::SECTION_TABLES[$key] ?? [] as $table) {
            if ($table === 'assessment_business_details') {
                $row = $section[$table][0] ?? [];      // one row, so put its fields straight in
                unset($row['form_id']);

                if ($row !== []) {
                    $row['business_owners'] = json_decode($row['business_owners'] ?? '[]', true) ?? [];
                }

                $data = array_merge($data, $row);
            } else {
                $data[$table] = $section[$table];      // a list of rows
            }
        }

        $section['data'] = (object) $data;

        return $section;
    }

    public function saveSection(string $id, string $key, array $data)
    {
        $section = $this->getSection($id, $key);

        if ($section === null) {
            return null;
        }

        if ($section['version'] !== $data['version']) {
            return false;
        }

        $this->db->transException(true)->transStart();

        // fill in questions
        foreach ($section['questions'] as $question) {
            $code = $question['code'];

            if (array_key_exists($code, $data['data'])) {
                $this->db->table('assessment_answer')->upsert([
                    'form_id' => $id,
                    'question_id' => $question['id'],
                    'answer' => $data['data'][$code]
                ]);
            }
        }

        // table questions
        foreach (self::SECTION_TABLES[$key] ?? [] as $name => $table) {
            if ($table === 'assessment_business_details') {
                $row = $data['data'];
                $row['business_owners'] = json_encode($row['business_owners'] ?? []);

                $this->saveTable($id, $table, [$row]);
                continue;
            }

            if (!isset($data['data'][$name])) {
                continue;
            }

            $this->saveTable($id, $table, $data['data'][$name]);
        }

        //save section
        $this->db->table('assessment_form_section')->upsert([
            'form_id' => $id,
            'section_id' => $section['id'],
            'is_complete' => $data['mark_complete'] ? 1 : 0,
            'version' => $data['version'] + 1
        ]);

        $this->db->transComplete();

        return $this->getSection($id, $key);
    }

    private function saveTable(string $id, string $table, array $rows)
    {
        $this->db->table($table)
            ->where('form_id', $id)
            ->delete();

        foreach ($rows as $row) {
            unset($row['id']);
            $row['form_id'] = $id;

            $this->db->table($table)->insert($row);
        }
    }

    private const SECTION_TABLES = [
        'business_details'       => ['assessment_business_details'],
        'ownership_partnerships' => ['assessment_shareholder'],
        'history_vision'         => ['assessment_strategic_goal', 'assessment_milestone', 'assessment_milestone_barrier'],
        'industry'               => ['assessment_value_driver'],
        'products_services'      => ['assessment_product'],
        'premises_assets'        => ['assessment_equipment'],
        'owner_hr'               => ['assessment_senior_member'],
        'finances'               => ['assessment_financial_year'],
    ];
}
