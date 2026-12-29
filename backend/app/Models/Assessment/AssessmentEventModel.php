<?php

namespace App\Models\Assessment;

use CodeIgniter\Model;

enum AssessmentEventStatus: string
{
    case Postponed = 'Postponed';
    case Completed = 'Completed';
    case Scheduled = 'Scheduled';
    case Cancelled = 'Cancelled';
    case Requested = 'Requested';
}

class AssessmentEventModel extends Model
{
    protected $table         = 'assessment_event';
    protected $primaryKey    = 'id';
    protected $allowedFields =
        [
            'smme',
            'programme',
            'assessment_date',
            'status',
            'scheduled_by',
            'scheduled_date'
        ];

    public function create($input)
    {
        $this->db->transStart();

        $id = $this->insert(array_intersect_key($input, array_flip($this->allowedFields)));

        if ($id === false) {
            $this->db->transComplete();
            return false;
        }

        foreach ($input['bdsp_participant'] as $empId) {
            $this->db->table('assessment_bdsp_participant')->insert([
                'assessment_id' => $id,
                'bdsp_emp'      => $empId,
            ]);
        }

        foreach (array_unique($input['smme_participant'] ?? []) as $empId) {
            $this->db->table('assessment_smme_participant')
                ->insert(['assessment_id' => $id, 'smme_emp' => $empId]);
        }

        foreach ($input['generic_participant'] ?? [] as $person) {
            $this->db->table('assessment_generic_participant')->insert([
                'assessment_id' => $id,
                'full_name'     => $person['full_name'],
                'role'          => $person['role'],
            ]);
        }

        foreach (array_unique($input['related_assessments'] ?? []) as $relatedId) {
            $this->db->table('related_assessments')
                ->insert(['assessment_id' => $id, 'related_assessment' => $relatedId]);
        }

        $this->db->transComplete();
        return $id;
    }

    public function getAll()
    {
        $db = db_connect();

        $assessments = $db->query(
            'SELECT a.*, s.smme_name, p.programme_name
            FROM assessment_event a
            JOIN smme s ON s.id = a.smme
            JOIN programme p ON p.id = a.programme
            '
        )->getResultArray();

        $sql = "
            SELECT 'bdsp' AS type, e.id, CONCAT_WS(' ', e.name, e.surname) AS name, e.role
            FROM assessment_bdsp_participant x
            JOIN bdsp_emp e ON e.id = x.bdsp_emp
            WHERE x.assessment_id = ?

            UNION ALL

            SELECT 'smme', e.id, CONCAT_WS(' ', e.name, e.surname), e.role
            FROM assessment_smme_participant x
            JOIN smme_emp e ON e.id = x.smme_emp
            WHERE x.assessment_id = ?

            UNION ALL

            SELECT 'other', NULL, full_name, role
            FROM assessment_generic_participant
            WHERE assessment_id = ?
        ";

        foreach ($assessments as &$a) {
            $a['participants'] = $db->query($sql, [$a['id'], $a['id'], $a['id']])->getResultArray();
            $a['smme'] = ['id' => (int) $a['smme'], 'name' => $a['smme_name']];
            $a['programme'] = ['id' => (int) $a['programme'], 'name' => $a['programme_name']];
            unset($a['smme_name'], $a['programme_name']);
        }

        return $assessments;
    }
}
