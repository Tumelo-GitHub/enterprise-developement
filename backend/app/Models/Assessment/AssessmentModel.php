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
            ->select('assessment_question.code, assessment_question.prompt, assessment_answer.answer')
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

        return $section;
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
