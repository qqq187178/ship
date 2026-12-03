local crazytankActiveVo = class("crazytankActiveVo")

function crazytankActiveVo:ctor()
    self.bp1VIPTb = {} --关卡战令 高级奖励购买记录 "k4":1,
    self.bp1Lv = (crazytankVoApi:getVo().adventure[1] or 1) - 1 --关卡战令 关卡进度
    self.bp1Log = {} --关卡战令 奖励领取记录 "w1":2,  w1为免费 w2为vip领取 记录最高领取到多少层
    self.bp1LvLog = {} --关卡战令 每期关卡进度记录，用于高级奖励回购 d1:5
    self.bp1Ver = 1 --关卡战令，当前版本
    self.bp2Ver = 1 --PVP战令，当前版本
    self.bp3Ver = 1 --任务战令，当前版本
    self.bp1St = 0 --关卡战令，当前版本的开始时间
    self.bp2VIPTime = 0 --PVP战令 高级奖励的失效时间
    self.bp2EXP = 0 --PVP战令 经验进度
    self.bp2Log = {} --PVP战令 奖励领取记录 "w2":2,  1为免费 2为vip领取
    self.st = 0
    self.et = 0
    self.bp3Score = 0--任务战令积分
    self.task1Score = 0--每日任务积分
    self.task2Score = 0--每周任务积分
    self.task1ProReward = {}--每日任务进度奖励领取情况
    self.task2ProReward = {}--每周任务进度奖励领取情况
    self.task1Re = {}--每日任务的任务进度情况，key为任务类型，返回-1时已领取
    self.task2Re = {}--每周任务的任务进度情况，key为任务类型，返回-1时已领取
    self.bp3Log = {}--任务战令领取情况
    self.bp3ZG2 = 0--是否已经购买直购礼包 1已购买
    self.bp3ZG3 = 0--是否已经购买军费礼包
    self.bp2StartTime = 0
    self.bp3StartTime = 0
    self.bp2EndTime = 0
    self.bp3EndTime = 0
    self.bossData = {0,0,0,0} --单次攻打的最高血量  凌晨时间戳 跨天重置。 已经领取到第几个宝箱了 当天已攻打次数
    self.JFData = {n=1,s=1,c=0} --当前阶段第几个任务 当前阶段 当前阶段开箱子数量
    self.db = {} --军费直购
    self.DRData = {0} --7日签到 0未领 1已领
    self.DRTime = nil --7日签到 上次签到日期
    self.aSignTime = 0--军团签到时间
    self.aShopTime = 0--军团商店刷新时间
    self.aShopData = {}--军团商店数据
    self.lockTb = {}--功能开启奖励已领列表
end

function crazytankActiveVo:setStEt(st,et,type)
    self.st = st
    self.et = et
end

function crazytankActiveVo:getLevel()
    self.bp1Lv = (crazytankVoApi:getVo().adventure[1] or 1) - 1
end

function crazytankActiveVo:refresh(data)
    if data.crazytank and data.crazytank.active and data.crazytank.active.sp then
        if data.crazytank.active.sp.n then
            self.aShopData = data.crazytank.active.sp.n
        end
        if data.crazytank.active.sp.st then
            self.aShopTime = data.crazytank.active.sp.st
        end
        if data.crazytank.active.sp.q then
            self.aSignTime = data.crazytank.active.sp.q
        end
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.we then
        if data.crazytank.active.we.n then
            self.DRData = data.crazytank.active.we.n
        end
        if data.crazytank.active.we.st then
            self.DRTime = data.crazytank.active.we.st
        end
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.ac then
        if data.crazytank.active.ac.n then
            if data.crazytank.active.ac.n == 0 then
                self.JFData.n = 1
            else
                self.JFData.n = data.crazytank.active.ac.n
            end
        end
        if data.crazytank.active.ac.s then
            self.JFData.s = data.crazytank.active.ac.s
        end
        if data.crazytank.active.ac.c then
            self.JFData.c = data.crazytank.active.ac.c
        end
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.boss then
        self.bossData = data.crazytank.active.boss
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.task then
        local nData = data.crazytank.active.task
        if nData.b then
            self.bp3Ver = nData.b
        end
        if nData.ts then
            self.bp3StartTime = nData.ts
        end
        if nData.pts then
            self.bp3EndTime = nData.pts
        end
        if nData.lb then
            self.bp3ZG2 = nData.lb
        end
        if nData.j then
            self.bp3ZG3 = nData.j
        end
        if nData.li1 then
            self.bp3Log[1] = nData.li1
        end
        if nData.li2 then
            self.bp3Log[2] = nData.li2
        end
        if nData.li3 then
            self.bp3Log[3] = nData.li3
        end
        if nData.t1 then
            self.task1Re = nData.t1
        end
        if nData.t2 then
            self.task2Re = nData.t2
        end
        if nData.r1 then
            self.task1ProReward = nData.r1
        end
        if nData.r2 then
            self.task2ProReward = nData.r2
        end
        if nData.c then
            self.bp3Score = nData.c
        end
        if nData.c1 then
            self.task1Score = nData.c1
        end
        if nData.c2 then
            self.task2Score = nData.c2
        end
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.war then
        local nData = data.crazytank.active.war
        if nData.sts then
            self.bp2StartTime = nData.sts
        end
        if nData.pts then
            self.bp2EndTime = nData.pts
        end
        if nData.pv then
            self.bp2VIPTime = nData.pv
        end
        if nData.exp then
            self.bp2EXP = nData.exp
        end
        if nData.pli then
            self.bp2Log = nData.pli
        end
        if nData.task then
            self.bp1VIPTb = nData.task
        end
        -- for i = 1, 20, 1 do
            if nData["li"] then
                self.bp1Log = nData["li"]
            end
        -- end
        -- if nData.li1 then
        --     self.bp1Log[1] = nData.li1
        -- end
        -- if nData.li2 then
        --     self.bp1Log[2] = nData.li2
        -- end
        -- if nData.li3 then
        --     self.bp1Log[3] = nData.li3
        -- end
        -- if nData.li4 then
        --     self.bp1Log[4] = nData.li4
        -- end
        -- if nData.li5 then
        --     self.bp1Log[5] = nData.li5
        -- end
        if nData.pvp then
            self.bp2Ver = nData.pvp
        end
        if nData.st then
            self.bp1LvLog = nData.st
        end
        if nData.jd then
            self.bp1Ver = nData.jd
        end
        if nData.zs then
            self.bp1St = nData.zs
        end
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.db then
        self.db = data.crazytank.active.db
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.cflb then
        self.cflb = data.crazytank.active.cflb
    end
    if data.crazytank and data.crazytank.active and data.crazytank.active.lock then
        self.lockTb = data.crazytank.active.lock
    end
end

return crazytankActiveVo
