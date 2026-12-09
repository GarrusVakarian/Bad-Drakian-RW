import {
  Box,
  Button,
  NoticeBox,
  Section,
  Stack,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { sanitizeHTML } from '../sanitize';

type Priority = 'Never' | 'Low' | 'Medium' | 'High';

type Job = {
  id: string;
  name: string;
  requirement?: string;
  priority?: Priority;
  raise: number;
  lower: number;
  description?: string;
  slots: number;
  round_contrib_points: number;
  has_details: BooleanLike;
  opens_familiar_setup?: BooleanLike;
};

type Data = {
  groups: { name: string; jobs: Job[] }[];
  loading: BooleanLike;
  locked: BooleanLike;
  jobless_role: string;
  last_class?: string;
};

const priorityColors = {
  Never: 'grey',
  Low: 'average',
  Medium: 'good',
  High: 'purple',
};

const JobRow = ({ job }: { job: Job }) => {
  const { act, data } = useBackend<Data>();
  const priority = job.priority ?? 'Never';

  return (
    <Stack align="center" mb={0.5}>
      <Stack.Item grow>
        {job.opens_familiar_setup ? (
          <Button
            tooltip="Customize your familiar"
            onClick={() => act('familiar_setup')}
          >
            {job.name}
          </Button>
        ) : job.requirement ? (
          <Box>{job.name}</Box>
        ) : (
          <Tooltip
            content={
              // eslint-disable-next-line react/no-danger
              <div
                dangerouslySetInnerHTML={{
                  __html: sanitizeHTML(
                    `${job.description ?? ''}<br>Slots: ${job.slots}${
                      job.round_contrib_points
                        ? ` · RCP: +${job.round_contrib_points}`
                        : ''
                    }`,
                  ),
                }}
              />
            }
          >
            {job.has_details ? (
              <Button onClick={() => act('details', { job: job.id })}>
                {job.name}
              </Button>
            ) : (
              <Box>{job.name}</Box>
            )}
          </Tooltip>
        )}
      </Stack.Item>
      <Stack.Item>
        {job.requirement === 'Banned' ? (
          <Button onClick={() => act('ban_details', { job: job.id })}>
            {job.requirement}
          </Button>
        ) : job.requirement ? (
          <Box color="label" fontSize="0.9em" textAlign="right">
            {job.requirement}
          </Box>
        ) : (
          <div
            onContextMenu={(event) => {
              event.preventDefault();
              if (!data.locked) {
                act('priority', { job: job.id, level: job.lower });
              }
            }}
          >
            <Button
              width="5.5em"
              color={priorityColors[priority]}
              disabled={!!data.locked}
              tooltip={job.name + ' priority: ' + priority}
              onClick={() => act('priority', { job: job.id, level: job.raise })}
            >
              {priority}
            </Button>
          </div>
        )}
      </Stack.Item>
    </Stack>
  );
};

export const ClassSelection = () => {
  const { act, data } = useBackend<Data>();

  return (
    <Window width={960} height={660} canClose={false}>
      <Window.Content scrollable>
        <Section
          title="Class priorities"
          buttons={<Button onClick={() => act('done')}>Done</Button>}
        >
          <Box mb={1}>
            Left-click a priority to raise it. Right-click to lower it.
          </Box>
          {!data.loading && (
            <Stack align="center">
              <Stack.Item>If your role is unavailable</Stack.Item>
              <Stack.Item>
                <Button onClick={() => act('jobless_role')}>
                  {data.jobless_role}
                </Button>
              </Stack.Item>
            </Stack>
          )}
        </Section>
        {data.loading ? (
          <NoticeBox>Classes are still loading.</NoticeBox>
        ) : (
          <>
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))',
                alignItems: 'start',
                gap: '8px',
              }}
            >
              {data.groups.map((group) => (
                <Section key={group.name} title={group.name}>
                  {group.jobs.map((job) => (
                    <JobRow key={job.id} job={job} />
                  ))}
                </Section>
              ))}
            </div>
            <Section mt={1}>
              {!!data.last_class && (
                <Button onClick={() => act('replay')}>
                  Play as {data.last_class} again
                </Button>
              )}
              <Button onClick={() => act('reset')}>Reset preferences</Button>
            </Section>
          </>
        )}
      </Window.Content>
    </Window>
  );
};
