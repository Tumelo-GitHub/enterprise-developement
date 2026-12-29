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

        if($template === null){
            return null;
        }

        return $this->db->table('assessment_section')
            ->where('template_id', $template['template_id'])
            ->orderBy('section_no')
            ->get()
            ->getResultArray();
    }
}
