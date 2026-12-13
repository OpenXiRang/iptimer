# iptimer

OpenXiRang `L4` 定时与混合信号外设域工作区，收敛 9 个独立可寻址逻辑包（并保留吸收变体的完整 Git 历史）：

- `timer`：多通道通用定时器（吸收 `hpet`、`pit` 变体历史与参考实现）
- `rtc`：实时时钟控制器（吸收 `cmos`、`grtc` 变体历史与参考实现）
- `wdt`：窗口看门狗定时器
- `pwm`：互补死区与 Sigma-Delta PWM 控制器
- `pattgen`：可编程序列发生器
- `qei`：正交编码器接口
- `tdc`：时间数字转换器
- `adc`：模数转换器控制前端
- `dac`：Sigma-Delta 数模转换器
