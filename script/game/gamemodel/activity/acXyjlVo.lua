acXyjlVo = activityVo:new()
function acXyjlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acXyjlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version=data.cfg
        end
        print_r(data, "acXyjlVo")
        
        ------充值任务、参加时间限制（每天0点到X点可以完成充值任务和使用参与券，剩下的时间用于结算）
        if data.activeTime then
            self.activeTime = data.activeTime
        end
        
        --锦鲤奖分组（1-将领，2-配件，3-异星科技，4-异星武器，5-超级装备，
        --6-补给舰，7-飞机技能，8-战舰，9-指挥官技能，10-异星宝石，11-将领装备，
        --12-钻石大礼包，13-消耗道具，99-其他）（根据这个显示锦鲤大奖的分组标题）
        if data.rewardTb and data.rewardTb.carpList then
            self.carpList = data.rewardTb.carpList
        end
        
        --充值奖励（累充、单笔，都是一次性的）
        if data.rewardTb and data.rewardTb.taskList then
            self.taskList = data.rewardTb.taskList
        end
        
        --前端展示X万钻大奖的X
        if data.worth then
            self.worth = data.worth
        end
        
        --参与需要的充值数
        if data.rechargeNeed then
            self.rechargeNeed = data.rechargeNeed
        end
        ------------------------------------------
        if data.t then--任务刷新时间（零点时间戳）
            self.t = data.t
        end
        
        if data.td then--当天累计充值钻石
            self.td = data.td
        end
        
        --上一期中奖名称
        if data.lastuname then
            self.lastuname = data.lastuname
        end
        
        --上一期中奖人所在服
        if data.lastserver then
            self.lastserver = data.lastserver
        end
        
        --上一期中奖人头像
        if data.lastpic then
            self.lastpic = data.lastpic
        end
        
        ---上一期中奖uid 如果这个值不大于0 或者不存在key 则上一期结果不显示
        if data.lastuid then
            self.lastuid = data.lastuid
        end
        
        --任务 ----0未完成 1可领取 2已领取
        if data.task then
            self.task = data.task
        end
        
        --今日是否参与锦鲤报名 （存报名时当天零点时间戳）
        if data.jt then
            self.jt = data.jt
        end
        
        --锦鲤参与券
        if data.xyjl_a1 then
            self.xyjl_a1 = data.xyjl_a1
        end
    end
end

function acXyjlVo:resetData()
    self.v = 0
end
