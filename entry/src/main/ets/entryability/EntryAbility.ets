import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import {
  loadGoal, loadGuard, loadHistory, loadQueue, loadProgress
} from '../data/AppStore';

const TAG: string = 'ChenxiToeic';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, TAG, 'Ability onCreate');
    // 启动时把本地持久化数据注入全局状态
    AppStorage.setOrCreate('goalInfo', loadGoal(this.context));
    AppStorage.setOrCreate('guardInfo', loadGuard(this.context));
    AppStorage.setOrCreate('scoreHistory', loadHistory(this.context));
    AppStorage.setOrCreate('learnQueue', loadQueue(this.context));
    AppStorage.setOrCreate('todayProgress', loadProgress(this.context));
  }

  onDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err: BusinessError) => {
      if (err.code) {
        hilog.error(0x0000, TAG, 'loadContent failed, code: %{public}d, msg: %{public}s',
          err.code, err.message);
        return;
      }
      hilog.info(0x0000, TAG, 'loadContent succeeded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, TAG, 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, TAG, 'Ability onBackground');
  }
}
