<?php

namespace App\Controllers\Assessment;

use App\Controllers\BaseController;
use App\Enums\AssessmentEventStatus;
use App\Models\AssessmentEventModel;

use CodeIgniter\HTTP\ResponseInterface;
use Exception;

use App\Enums\AssessmentEventStatus;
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
            'smme_id' => 'required',
            'programme_id' => 'required',
            'assessment_date' => 'required',
            'status' => 'required|in_list[$statuses]',
            'bdsp_participant' => 'required'
        ];

        $input = $this->getRequestInput($this->request);
        if (!$this->validateRequest($input, $rules)) {
            return $this->getResponse(
                $this->validator->getErrors(),
                ResponseInterface::HTTP_BAD_REQUEST
            );
        }

        if ($input['status'] == AssessmentEventStatus::Scheduled->value) {
            $rules = [
                'scheduled_by' => 'required',
                'scheduled_date' => 'required'
            ];

            if (!$this->validateRequest($input, $rules)) {
                return $this->getResponse(
                    $this->validator->getErrors(),
                    ResponseInterface::HTTP_BAD_REQUEST
                );
            }
        }

        $model = new AssessmentEventModel();
        $data = array_intersect_key($input, array_flip($model->allowedFields));
        $id = $model->insert($data);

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

}
