# ArduPilot 3-Drone Follow Mode in Gazebo

本專案示範了如何在 **Gazebo (Harmonic)** 模擬環境中，使用 **ArduPilot SITL** 架設 3 台 Iris 四軸無人機，並透過 MAVLink 路由實現「1 台長機、2 台僚機 (V字編隊)」的 Follow Mode (跟隨模式)。

## 系統與版本需求

* **作業系統**: Ubuntu 22.04 (或更新版本)
* **Python**: Python 3.10+
* **模擬器**: Gazebo Sim v8.10.0 (Gazebo Harmonic)
* **飛控軟體**: ArduPilot (支援 JSON backend 的較新版本，如 Copter-4.3+)
* **Gazebo 外掛**: [ardupilot_gazebo](https://github.com/ArduPilot/ardupilot_gazebo) (需支援 JSON Protocol，Magic Number = 18458)
* **連線工具**: 支援 SSH / PuTTY (腳本已內建 `DISPLAY=:0` 修正無螢幕輸出的問題)

## 專案架構與原理

* **模型與環境 (`iris_runway_follow.sdf`, `models/`)**: 
  客製化了 3 台獨立的 Iris 無人機模型，並將各自的通訊埠 (`fdm_port_in`) 區分為 `9002`、`9012`、`9022` 以避免物理引擎衝突。
* **通訊協定修正 (`-f JSON`)**: 
  為配合新版 Gazebo Plugin，所有飛控啟動腳本皆強制使用 `JSON` 框架，並手動掛載 `gazebo-iris.parm` 來補足物理參數。
* **MAVLink 路由轉發 (Telemetry Routing)**: 
  為了讓僚機接收到長機的位置，1號機會將遙測數據廣播至 UDP `14562` 與 `14572`。2、3號機的 MAVProxy 則透過 `--out=udpin...` 監聽該埠，並成功轉發至底層飛控，突破了 MAVProxy 「Master to Master」的封包阻擋限制。

## 如何啟動專案

為了確保 SITL 能穩定執行且不因背景任務互相干擾，我們採用 4 個獨立的終端機來啟動。請依序開啟 4 個全新的終端機視窗並執行：

### 1. 啟動 Gazebo 模擬環境
```bash
cd /path/to/3_drone_follow_mode
bash start_gazebo.sh
```
*(此時 Gazebo 畫面會開啟，但時間會因為 Lock-step 機制暫停，等待飛控連線。)*

### 2. 啟動無人機群
分別在另外 3 個終端機執行：
```bash
# 終端機 2：啟動長機 (Leader)
bash start_drone1.sh

# 終端機 3：啟動僚機 1 (Follower 1)
bash start_drone2.sh

# 終端機 4：啟動僚機 2 (Follower 2)
bash start_drone3.sh
```

### 3. 操作跟隨起飛 (Follow Mode)
等所有飛機連線完畢，Gazebo 時間開始跳動後，在各台飛機的終端機中輸入指令：

**先讓僚機升空並進入跟隨待命：**
在 2號機 與 3號機 的終端機分別輸入：
```text
mode guided
arm throttle
takeoff 5
```
等它們飛到 5 公尺懸停後，輸入：
```text
mode follow
```

**最後讓長機起飛：**
在 1號機 的終端機輸入：
```text
mode guided
arm throttle
takeoff 5
```
*(當 1號機起飛後，2、3號機會立刻取得 1號機的座標，自動補位至左後與右後 5 公尺處的 V 字編隊，並跟著 1號機移動！)*
