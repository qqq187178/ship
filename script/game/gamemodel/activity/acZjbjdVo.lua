acZjbjdVo = activityVo:new()
function acZjbjdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acZjbjdVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acZjbjdVo")
        
        if data.levelLimit then ---限制等级
            self.levelLimit = data.levelLimit
        end
        
        if data.tokenPro then ---x个碎片兑换1个
            self.tokenPro = data.tokenPro
        end
        
        if data.cost then ---兑换1个令牌所消耗的钻石
            self.cost = data.cost
        end
        
        if data.actpropS then ---牌子,牌子碎片
            self.actpropS = data.actpropS
        end
        
        if data.task then ---xh1 消耗技能专精, xh2 消耗高级技能专精,sj 升级飞机技能,fj 分解绿色飞机技能,fj1 分解蓝色飞机技能
            self.task = data.task
        end
        
        if data.showReward then
            self.showReward = data.showReward
        end

        if data.gift then
            self.gift = data.gift
        end

        if data.drawNum then --连抽次数
            self.drawNum = data.drawNum
        end
        
        ------------------------------------------
        if data.t then
            self.t = data.t
        end

        if data.exlog then --兑换进度箱 领取记录 ---0未领取 1已领取
            self.exlog = data.exlog
        end
        
        if data.zjbjd_pz1 then---令牌数量
            self.zjbjd_pz1 = data.zjbjd_pz1
        end

        if data.zjbjd_pz2 then---令牌碎片数量
            self.zjbjd_pz2 = data.zjbjd_pz2
        end

        ---任务数据 
        ----当前值
        ----是否已领取 0未领取 1已领取
        if data.tk then            
            self.tk = data.tk
        end

        --兑换次数（用于领取兑换箱进度奖励）
        if data.cn then            
            self.cn = data.cn
        end
    end
end

function acZjbjdVo:resetData()
    self.v = 0
end
