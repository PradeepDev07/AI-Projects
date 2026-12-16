import React from "react";
import {Composition} from "remotion";
import {InternetExplainer} from "./InternetExplainer";

export const RemotionRoot: React.FC = () => (
  <Composition
    id="InternetExplainer"
    component={InternetExplainer}
    durationInFrames={54000}
    fps={30}
    width={1080}
    height={1920}
  />
);
