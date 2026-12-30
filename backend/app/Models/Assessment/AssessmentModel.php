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
    protected $allowedFields = ['status'];

    public function getAll(array $filters = [])
    {

        $this->select('assessment_form.*, smme.id AS smme_id, smme.smme_name AS smme_name')
            ->select("CONCAT_WS(' ', user.first_name,user.last_name) as assessor_name", false)
            ->join('assessment_event', 'assessment_event.id = assessment_form.assessment_id')
            ->join('smme', 'smme.id = assessment_event.smme')
            ->join('user', 'user.id = assessment_form.consultant_id', 'left');

        if (!empty($filters['smme_name'])) {
            $this->like('smme.smme_name', $filters['smme_name']);
        }

        if (!empty($filters['status'])) {
            $this->like('assessment_form.status', $filters['status']);
        }

        if (!empty($filters['assessor_id'])) {
            $this->like('assessment_form.consultant_id', $filters['assessor_id']);
        }

        return $this->findAll();
    }

    public function getById(string $id)
    {
        return $this->select('assessment_form.*, smme.id AS smme_id, smme.smme_name AS smme_name')
            ->select("CONCAT_WS(' ', user.first_name,user.last_name) as assessor_name", false)
            ->join('assessment_event', 'assessment_event.id = assessment_form.assessment_id')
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

        return $this->db->table('assessment_section')
            ->where('template_id', $template['template_id'])
            ->orderBy('section_no')
            ->get()
            ->getResultArray();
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
        foreach (self::SECTION_TABLES[$key] ?? [] as $table) {
            if (!isset($data['data'][$table])) {
                continue;
            }

            $this->saveTable($id, $table, $data['data'][$table]);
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

        foreach($rows as $row){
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
