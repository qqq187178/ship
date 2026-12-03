-- 活动 幻海争锋
acHhzfVo = activityVo:new()

function acHhzfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/seaWarCfg"

    self.ast = 0
    self.fr = 0
    self.applyinfo = {}
    self.skills_id = {0,0,0}
    self.skills_value = {0,0,0}
    self.sys = {}
    self.point = 0
    self.wtime = 0
    return nc
end

function acHhzfVo:updateSpecialData(data)

    if data.applyinfo then
        self.applyinfo = data.applyinfo
    end
    
    if data.lines then
        self.lines = {}
        for k,v in pairs(data.lines) do
            local lineVo = {}
            lineVo.lid = v[1]
            lineVo.st = v[2]
            lineVo.et = v[3]
            lineVo.uid = v[4]
            lineVo.skin = v[5]
            lineVo.type = v[6] --战斗 拾取  返航
            lineVo.oid = v[7] --目标的id
            lineVo.targetid = v[8] --目标
            lineVo.base = v[9] --起始点
            lineVo.cid = v[10] --第几支部队
            lineVo.set = v[11] or v[3] --初始结束时间
            if v[6]~=3 then --0战斗 1拾取 3返航
                lineVo.et = lineVo.et-1 --服务器时间返回会比到达时间提前1秒，比如出发队列et是19000，推送的返回是18999
            end
            table.insert(self.lines, lineVo)
        end
    end

    if data.win then
        self.win = data.win
    end
    local userInfo = data.seauser
    if userInfo then
        if userInfo.rid then
            self.rid = userInfo.rid --房间id
        end
        --初始化的6组最大带兵量及兵种 设置部队的id一致数量不能超过此标准
        if userInfo.mtroops then
            self.mtroops = userInfo.mtroops
        end
        if userInfo.props then
            self.props = userInfo.props --带过来的所有道具
            local tb = {}
            for k,v in pairs(userInfo.props) do
                local xb = Split(k, "seawars_")
                local key = xb[2]
                tb[key] = v
            end
            self.props = tb
        end
        if userInfo.gather then
            self.gather = userInfo.gather --采集速度的加成值
        end
        if userInfo.p then
            self.caijiSpeed = userInfo.p --采集速度的加成值
        end
        if userInfo.attack then
            self.attack = userInfo.attack --进攻队列
        end
        if userInfo.troops then
            self.troops = userInfo.troops --家里的部队信息所有的包括预备役
        end
        if userInfo.wtime then
            self.wtime = userInfo.wtime --占领主城的时间长度
        end
        if userInfo.point then
            self.point = tonumber(userInfo.point) --采集积分 （也是任务的）
        end
        if userInfo.speed then
            self.speed = userInfo.speed --行军加速的加成值
        end
        if userInfo.x then
            self.x = userInfo.x --自己的主基地坐标
        end
        if userInfo.y then
            self.y = userInfo.y --自己的主基地坐标
        end
        if userInfo.fc then
            self.fc = userInfo.fc --战力
        end
        if userInfo.skills then
            self.skills = userInfo.skills --对应使用时间
        end
        if userInfo.capacity then
            self.capacity = userInfo.capacity --载重
        end
        if userInfo.dtroops then
            self.dtroops = userInfo.dtroops --本次玩法阵亡的船 
        end
        if userInfo.rank then
            self.rank = userInfo.rank
        end
        if userInfo.updated_at then
            self.updated_at = userInfo.updated_at
        end
        if userInfo.updated_at then
            self.updated_at = userInfo.updated_at
        end
        if userInfo.mapdata then
            self.mapdata = userInfo.mapdata --b1随机搬家次数 --b2指定搬家次数
        end
        local skinData = userInfo.skin and userInfo.skin[3]
        if skinData then
            self.card = skinData.card
            self.suit = skinData.suit
            self.medal = skinData.medal
            self.imid = skinData.imid
            self.arinfo = skinData.arinfo
        end

    end
    if data.cfg then
        self.version = data.cfg
        self.acCfg = seaWarCfg
        self.appear = 1
    end
        
    local httphost = data.httphost
    if httphost then
        if httphost.host then
            self.host = httphost.host
        end
        if httphost.port then
            self.port = httphost.port
        end
    end

    local scrossinfo = data.scrossinfo
    if scrossinfo then
        if scrossinfo.ast then
            self.ast = scrossinfo.ast --报名场次的开始时间戳
        end
        if scrossinfo.point then
            self.point = tonumber(scrossinfo.point) --采集积分 （也是任务的）
        end

        if scrossinfo.wtime then
            self.wtime = scrossinfo.wtime --占领主城的时间长度
        end

        if scrossinfo.fr then
            self.fr = scrossinfo.fr --当前服的战力排名，用来限制报名
        end

        if scrossinfo.props then
            self.props = scrossinfo.props --道具信息
        end

        if scrossinfo.tinfo then
            self.tinfo = scrossinfo.tinfo --部队信息
        end

        if scrossinfo.tank then
            self.tank = scrossinfo.tank --所有的部队
        end

        if scrossinfo.cost then
            self.costNum = scrossinfo.cost --兑换的积分
        end

        if scrossinfo.info then
            self.info = scrossinfo.info
            if scrossinfo.info.skills and self.acCfg then
                self.skills_id = {0,0,0}
                self.skills_value = {0,0,0}
                for i=1,3 do
                    for k3,v3 in pairs(scrossinfo.info.skills) do
                        for k,v in pairs(self.acCfg.skills) do
                            for k2,v2 in pairs(v) do
                                if v2==k3 then
                                    self.skills_id[k] = k3
                                    self.skills_value[k] = v3
                                end
                            end
                        end
                    end
                end
            end
            if scrossinfo.info.sys then
                self.sys = scrossinfo.info.sys
            end
            self.rid = scrossinfo.info.rid -- 用来修改消息参数
            self.rids = scrossinfo.info.rids or {} -- 参加过的房间id
            for k,v in pairs(self.rids) do
                if type(v) ~= "number" then
                    self.rids[k] = 0
                end
            end
            self.applys = scrossinfo.info.applys or {} -- 参加过的场次的时间
            self.point = scrossinfo.info.point --采集的资源
            self.dtroops = scrossinfo.info.dtroops --死亡的坦克
            self.tr = scrossinfo.info.tr or 0 --=领取到第几个任务的下标
            self.ts = scrossinfo.info.ts --跨天清除的时间戳 （当天零点跨天清除tr和point
            self.gts = scrossinfo.info.gts
            self.r = scrossinfo.info.r --排行奖励领取标志 领取到第几轮的
            self.b = scrossinfo.info.b --购买记录 i拼上的配置的下标
            self.bt = scrossinfo.info.bt --当天购买凌晨时间戳。跨天前端把b字段重置空
            if self.bt~=G_getWeeTs(base.serverTime) then
                self.b = {}
            end
        end
    end
end