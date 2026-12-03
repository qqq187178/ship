acBjbzVo = activityVo:new()
function acBjbzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/bjbzCfg"
    self.initLocalCfg = 0 -- 是否已加载本地配置
    
    return nc
end

function acBjbzVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acBjbzVo")
        
        if(data.cfg and bjbzCfg["cfg"..data.cfg] and self.initLocalCfg == 0)then
            local cfg = bjbzCfg["cfg"..data.cfg]
            
            --每X份密码图中有一份正确密码（即每达到X张密码图时抽取一个幸运观众）（注意同一期内，参与的玩家最多只能获得一次奖励，跨期及其他活动互相之间是无限制的）
            self.sectionNum = cfg.sectionNum
            --奖励上限（防爆措施，每次活动最多投放这些数量的大奖）
            self.maxGift = cfg.maxGift
            ---前端显示的大奖价值
            self.worth = cfg.worth 
            --彩票道具
            self.voteItem = cfg.voteItem
            --抽奖用道具
            self.costItem = cfg.costItem
            --钻石单抽价格
            self.cost1 = cfg.cost1
            --抽奖多抽次数（X连抽）
            self.costMul = cfg.costMul
            --钻石多抽价格      注意如果有抽奖用道具时，优先消耗抽奖道具，不足costMul的数量时，需要补充的钻石=（costMul-抽奖道具剩余数量）*cost2/costMul
            self.cost2 = cfg.cost2
            --抽奖阶段奖励的阶段
            self.step = cfg.step
            --礼包内容
            self.gift = cfg.gift
            --抽奖阶段奖励
            self.stepList = cfg.stepList
            --奖池
            self.pool = cfg.pool
            --充值奖励（累充、单笔，都是一次性的）
            self.taskList = cfg.taskList
            
            self.initLocalCfg = 1
        end
        
        --------------------------------------
        -- 当前发出密码的数量
        if data.pwd then
            self.pwd = data.pwd
        end

        -- 是否领取大奖 0 未领取，1领取
        if data.get then
            self.get = data.get
        end

        -- 任务  012，未完成/可领取/已领取
        if data.task then
            self.task = data.task
        end

        -- 宝箱  012，未完成/可领取/已领取
        if data.box then
            self.box = data.box
        end

        -- 当前拥有的彩票号码
        if data.ticket then
            self.ticket = data.ticket
        end

        -- 累计充值
        if data.gems then
            self.gems = data.gems
        end

        --达到条件单次充值
        if data.gold then
            self.gold = data.gold
        end

        --复刻纸数量
        if data.bjbz_a1 then
            self.bjbz_a1 = data.bjbz_a1
        end

        --收集（抽奖）次数
        if data.times then
            self.times = data.times
        end

        --中奖名单
        if data.list then
            self.list = data.list
        end
    end
end

function acBjbzVo:resetData()
    self.v = 0
end
