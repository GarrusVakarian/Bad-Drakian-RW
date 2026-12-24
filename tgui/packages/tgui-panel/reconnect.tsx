import { useDispatch } from 'tgui/backend';
import { Button } from 'tgui-core/components';

import { manualReconnect } from './game/actions';

let url: string | null = null;

setInterval(() => {
  Byond.winget('', 'url')
    .then((currentUrl) => {
      // Local DMB sessions have port zero and cannot be relaunched by URL.
      if (currentUrl && !currentUrl.match(/:0$/)) {
        url = currentUrl;
      }
    })
    .catch(() => {
      // A cached URL is optional for the native reconnect command.
    });
}, 5000);

export const ReconnectButton = () => {
  const dispatch = useDispatch();
  return (
    <>
      <Button
        color="white"
        onClick={() => {
          dispatch(manualReconnect());
        }}
      >
        Reconnect
      </Button>
      {!!url && (
        <Button
          color="white"
          icon="power-off"
          tooltip="Relaunch game"
          tooltipPosition="bottom-end"
          onClick={() => {
            location.href = `byond://${url}`;
            Byond.command('.quit');
          }}
        />
      )}
    </>
  );
};
