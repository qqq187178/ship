acLhljBoxVo = activityVo:new()

function acLhljBoxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.level = 1
    self.exp = 0
    self.r1 = 0
    self.r2 = 0
    self.boxlv = 1
    self.boxnum = 0
    self.boxup = 0
    self.boxup_et = 0
    self.lastlottery = {}
    self.haveowned = {}
    self.haveeffowned = {}
    self.used = {}
    self.title = {}
    self.adventure = {1, 0}
    self.task = {1, 0}
    self.props = {}
    self.challenge = {}
    self.wing = {0, 0, 1, 0}
    self.view = 1
    self.aid = 0
    self.alliancename = nil
    self.alliance = nil   --aid
    self.troops = {}

    nc.aircraft = {}
    require "luascript/script/config/gameconfig/crazyTankGuideCfg"
    require "luascript/script/game/newguid/crazyTankGuideMgr"
    require "luascript/script/game/gamemodel/crazytank/crazytankMath"
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxCfg"
    return nc
end

-- function acLhljBoxVo:clear()
--     self.aircraft = {}
-- end

function acLhljBoxVo:updateSpecialData(data)
    if data ~= nil then

        if data.troops then --战舰列表
            self.troops = data.troops
        end 
        if data.level then
            self.level = data.level --系统等级
        end
        if data.exp then
            self.exp = data.exp or 0 --系统当前经验
        end
        if data.r1 then
            self.r1 = data.r1 or 0 --金币
        end
        if data.r2 then
            self.r2 = data.r2 or 0 --钻石
        end
        if data.boxlv then
            self.boxlv = data.boxlv or 1 --宝箱等级
        end
        if data.boxnum then
            self.boxnum = data.boxnum or 0 --宝箱数量
        end
        if data.boxup then
            self.boxup = data.boxup or 0 --宝箱升级进度
        end
        if data.boxup_et then
            self.boxup_et = data.boxup_et or 0 --宝箱升级结束时间
        end
        if data.lastlottery then
            self.lastlottery = data.lastlottery or {} --最近一次开启宝箱的装备数据
        end
        if data.haveowned then
            self.haveowned = data.haveowned or {} --已经获取过的装备
        end

        if data.aircraft then -- 航母抽奖数据
            self.aircraft = data.aircraft
        end

        if data.wingfc then
            self.wingfc = data.wingfc
        end
    
        if data.haveeffowned then
            self.haveeffowned = data.haveeffowned --已获取过的受击特效
        end
    
        if data.used then
            self.used = data.used or {} --当前装配的装配，12个位置
        end
        if data.title then
            self.title = data.title or {} --称号相关数据
        end
        if data.adventure then
            self.adventure = data.adventure or {1, 0} --关卡数据
        end
        if data.task then
            self.task = data.task or {1, 0} --任务数据
        end
        if data.props then
            self.props = data.props or {} --材料道具数据
        end
        if data.challenge then
            self.challenge = data.challenge or {} --副本数据
        end
        if data.wing then
            self.wing = data.wing or {0, 0, 1, 0, {}} --飞艇
        end
    
        if data.active then --活动数据
            self.active = data.active
        end
    
        if data.info then --属性
            self.info = data.info
        end
    
        if data.pkprop then --挑战券每日掉落数据
            self.pkprop = data.pkprop
        end
    
        if data.fc then --战力
            self.power = data.fc
        end
    
        if data.view then --坦克外观
            self.view = data.view
        end
    
        if data.beAtteffview then --坦克受击外观
            self.beAtteffview = data.beAtteffview
        end
    
        if data.mount then --坐骑数据
            self.mount = data.mount
        end
    
        --玩家系统的属性详情，后台计算好的，一般是跨服数据，本服是前后台自己算属性
        if data.attributesDetail then
            self.attributesDetail = data.attributesDetail
        end
    
        if data.pet then --宠物数据
            self.pet = data.pet
        end
        if data.pic then --头像
            self.pic = data.pic
        end
        if data.bpic then --头像框
            self.bpic = data.bpic
        end
        if data.ulimit then --解锁的头像头像框
            self.ulimit = data.ulimit
        end
        if data.alliance then
            self.aid = data.alliance
        end
        if data.alliance then
            self.alliance = data.alliance
        end
        if data.alliancename then
            self.alliancename = data.alliancename
        end
    
        if data.list then
            self.list = data.list
        end
    
        if data.rank then
            self.rank = data.rank
        end

        local maxItemKey = 8 -- 当前道具key对应的最大值，目前最大的是p7
        if data.props then
            for i = 1, maxItemKey, 1 do
                if data.props["p"..i] then
                    self["p"..i] = data.props["p"..i]
                else
                    self["p"..i] = 0
                end
                -- if self["p"..i] == nil then
                --     self["p"..i] = 0
                -- end
            end
        end
    
        if data.cflb then
            if not self.active then
                self.active = {}
            end
            self.active.cflb = data.cflb
            if acLhljBoxVoApi and acLhljBoxVoApi.getActiveVo then
                local activeVo = acLhljBoxVoApi:getActiveVo()
                activeVo.cflb = data.cflb
            end
        end
    end
end

function acLhljBoxVo:refreshTower(data)
    self.crazytower = self.crazytower or {}
    if data then --塔的数据
        if data.ranklist then --排行榜
            self.crazytower.ranklist = data.ranklist
        end
        if data.info then
            self.crazytower.info = data.info
        end
        if data.max then --本周最高
            self.crazytower.max = data.max
        end 
        
        if data.cid then --当前
            self.crazytower.cid = data.cid
        end

        if data.attr then --当前
            self.crazytower.attr = data.attr
        end 
        if data.pos then --购买过一次。到时候和初始化给的相加
            self.crazytower.pos = data.pos
        end 

       
         
    end
end

-- return acLhljBoxVo
