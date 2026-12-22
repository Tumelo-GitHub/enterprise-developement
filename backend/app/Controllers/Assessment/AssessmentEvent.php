<?php

namespace App\Controllers\Assessment;

use App\Controllers\BaseController;
use App\Enums\Assessment\AssessmentEventStatus;
use App\Models\Assessment\AssessmentEventModel;

use CodeIgniter\HTTP\ResponseInterface;
use Exception;

class AssessmentEvent extends BaseController
{
    public function getAll()
    {
        $model = new AssessmentEventModel();


        try {
            $events = $model->findAll();

            if (!$events)
                return $this->response
                    ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                    ->setJSON([
                        'message' => 'No Events found'
                    ]);

            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_OK)
                ->setJSON([
                    'message' => 'success',
                    'data' => $events
                ]);
        } catch (Exception $ex) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_INTERNAL_SERVER_ERROR)
                ->setJSON([
                    'message' => 'Error fetching events'
                ]);
        }

    }

    public function getEventById($id)
    {
        $model = new AssessmentEventModel();

        try {
            $event = $model->find($id);

            if (!$event)
                return $this->response
                    ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                    ->setJSON([
                        'message' => 'No event found'
                    ]);

            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_OK)
                ->setJSON([
                    'message' => 'success',
                    'data' => $event
                ]);

        } catch (Exception $ex) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_INTERNAL_SERVER_ERROR)
                ->setJSON([
                    'message' => 'Error fetching events'
                ]);
        }
    }

    public function create()
    {

        $statuses = implode(',', array_column(AssessmentEventStatus::cases(), 'value'));

        $rules = [
            'smme' => 'required|is_not_unique[smme.id]',
            'programme' => 'required|is_not_unique[programme.id]',
            'assessment_date' => 'required|valid_date[Y-m-d]',
            'status' => "required|in_list[$statuses]",
            'bdsp_participant' => 'required|is_not_unique[bdsp_emp.id]',
        ];

        $input = $this->getRequestInput($this->request);

        if ($input['status'] == AssessmentEventStatus::Scheduled->value) {
            $rules['scheduled_by'] = 'required';
        }

        if (!empty($input['smme_participant'])) {
            $rules['smme_participant.*'] = 'required|is_not_unique[smme_emp.id]';
        }

        if (!empty($input['related_assessments'])) {
            $rules['related_assessments.*'] = 'required|is_not_unique[assessment.id]';
        }
        if (!empty($input['generic_participant'])) {
            $rules['generic_participant.*.full_name'] = 'required|max_length[50]';
            $rules['generic_participant.*.role'] = 'required|max_length[50]';
        }

        if (!$this->validateRequest($input, $rules)) {
            return $this->getResponse(
                $this->validator->getErrors(),
                ResponseInterface::HTTP_BAD_REQUEST
            );
        }

        $model = new AssessmentEventModel();
        $id = $model->create($input);

        if ($id === false) {
            return $this->getResponse(
                ['message' => 'Could not save event'],
                ResponseInterface::HTTP_INTERNAL_SERVER_ERROR
            );
        }

        return $this->getResponse(
            ['message' => 'success'],
            ResponseInterface::HTTP_CREATED
        );
    }

    public function updateStatus($id) 
    {
        $statuses = implode(',', array_column(AssessmentEventStatus::cases(), 'value'));

        $input = $this->getRequestInput($this->request);
        if(!is_array($input))
        {
            $input = [];
        }

        $model = new AssessmentEventModel();

        try {
            $event = $model->find($id);

            // Empty
            if(!$event) {
                return $this->getResponse(['message' => 'No event found'],ResponseInterface::HTTP_NOT_FOUND);
            }

            $rules = ['status' => "required|string|in_list[$statuses]",];

            if(($input['status'] ?? null) === AssessmentEventStatus::Scheduled-> value && empty($event['scheduled_by'])) {
                $rules = ['status' => "required|string|in_list[$statuses]",];
            } elseif (isset($input['scheduled_by'])) {
                $rules['scheduled_by'] = 'string|max_length[50]';
            }

            if(!$this->validateRequest($input, $rules)) {
                return $this->getResponse($this->validator->getErrors(), ResponseInterface::HTTP_BAD_REQUEST);
            }

            $data = ['status' => $input['status']];

            if(!empty($input['scheduled_by'])) {
                $data['scheduled_by'] = $input['scheduled_by'];
            }

            if(!$model->update($id, $data)) {
                return $this->getResponse(['message' => 'Could no update event status'], ResponseInterface::HTTP_INTERNAL_SERVER_ERROR);
            }

            return $this->getResponse(['message' => 'success', 'data' => $model->find($id)]);

        } catch (Exception $ex) {
            return $this->getResponse(['message' => 'Error updating event status'],ResponseInterface::HTTP_INTERNAL_SERVER_ERROR);
        }
    }

}
