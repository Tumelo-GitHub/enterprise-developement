<?php

namespace App\Controllers\Assessment;

use App\Controllers\BaseController;
use App\Models\Assessment\AssessmentModel;
use App\Models\Assessment\AssessmentStatus;

use CodeIgniter\HTTP\ResponseInterface;
use Exception;

class Assessment extends BaseController
{
    public function create()
    {
        $model = new AssessmentModel();
        $body = $this->request->getJSON(true) ?? [];
        $event_id = (int) ($body['event_id'] ?? 0);

        $assessment_id = $model->create($event_id);

        if ($assessment_id === null) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'Event not found']);
        }

        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_CREATED)
            ->setJSON(['data' => $this->formatAssessment($model->getById($assessment_id))]);
    }

    public function getAll()
    {
        $model = new AssessmentModel();
        $filters = $this->request->getGet();
        $assessments = $model->getAll($filters);
        if (!$assessments) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'No Assessments found']);
        }

        $rows = array_map(fn($row) => $this->formatAssessment($row), $assessments);
        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_OK)
            ->setJSON([
                'data' => $rows,
                'meta' => [
                    'page' => $model->pager->getCurrentPage(),
                    'per_page' => $model->pager->getPerPage(),
                    'total' => $model->pager->getTotal()
                ]
            ]);
    }

    public function getAssessmentById(string $id)
    {
        $model = new AssessmentModel();
        $assessment = $model->getById($id);

        if (!$assessment) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'No Assessments found']);
        }

        $data = $this->formatAssessment($assessment);
        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_OK)
            ->setJSON(['data' => $data]);
    }

    public function updateStatus(string $id)
    {
        $model = new AssessmentModel();
        $data = $this->request->getJSON(true) ?? [];

        $status = AssessmentStatus::tryFrom($data['status']);

        if ($status === null) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'Missing or invalid status']);
        }

        if ($model->find($id) === null) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'Assessment not found']);
        }

        $model->update($id, ['status' => $status->value]);

        return $this->response->setJSON(['data' => $this->formatAssessment($model->getById($id))]);
    }

    public function getSectionSummary(string $id)
    {
        $model = new AssessmentModel();

        $summary = $model->getSectionSummary($id);

        if ($summary === null) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'Missing or invalid assessment']);
        }

        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_OK)
            ->setJSON(['data' => $summary]);
    }

    public function getSection(string $id, string $key)
    {
        $model = new AssessmentModel();

        $section = $model->getSection($id, $key);

        if ($section === null) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                ->setJSON(['message' => 'Missing or invalid assessment']);
        }

        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_OK)
            ->setJSON(['data' => $section]);
    }

    public function saveSection(string $id, string $key)
    {
        $model = new AssessmentModel();
        $data = $this->request->getJSON(true) ?? [];

        $result = $model->saveSection($id, $key, $data);

        // if ($result === null) {
        //     return $this->response
        //         ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
        //         ->setJSON(['message' => 'Missing or invalid assessment']);
        // }

        // if ($result === false) {
        //     return $this->response
        //         ->setStatusCode(ResponseInterface::HTTP_CONFLICT)
        //         ->setJSON(['message' => 'Version error, please refresh']);
        // }

        return $this->response
            ->setStatusCode(ResponseInterface::HTTP_OK)
            ->setJSON(['data' => $result]);
    }

    private function formatAssessment(array $row)
    {
        $row['smme'] = [
            'id' => $row["smme_id"],
            'name' => $row['smme_name']
        ];

        if ($row['consultant_id'] === null) {
            $row['assessor'] = ['id' => 0, 'name' => 'Not assigned yet'];
        } else {
            $row['assessor'] = ['id' => $row['consultant_id'], 'name' => $row['assessor_name']];
        }

        $total = (int) $row['sections_total'];
        $completed = (int) $row['sections_completed'];

        $row['section_progress'] = [
            'completed' => $completed,
            'total' => $total,
            'percent' => $total > 0 ? round($completed / $total * 100) : 0
        ];

        $row['date'] = $row['updated_at'];
        $row['started_at'] = $row['created_at'];
        $row['ended_at'] = $row['submitted_at'];

        unset(
            $row['smme_id'],
            $row['smme_name'],
            $row['assessment_form.consultant_id'],
            $row['consultant_id'],
            $row['assessor_name'],
            $row['sections_total'],
            $row['sections_completed'],
            $row['created_at'],
            $row['updated_at'],
            $row['submitted_at']
        );

        $row['id'] = (int)$row['id'];
        $row['event_id'] = (int)$row['event_id'];

        return $row;
    }
}
