acFjjnbhjhVo = activityVo:new()
function acFjjnbhjhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    require "luascript/script/config/gameconfig/fjjnbhjhCfg"
    self.epScoureTb = fjjnbhjhCfg.sequipList[1].p
    
    return nc
end

function acFjjnbhjhVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acFjjnbhjhVo")
        if data.cost1 then
            self.cost1 = data.cost1
        end
        if data.cost2 then
            self.cost2 = data.cost2
        end
        if data.showList then
            self.showList = data.showList
        end
        if data.flash then
            self.flickTb = data.flash
        end
        if data.decompose and data.decompose.colorChange then
            self.colorScoureTb = data.decompose.colorChange[1]
        end
        
        -- 任务数据
        -- "task": [
        --     [
        --       0,---完成任务条件值
        --       0---0未领取 1已领取
        --     ],
        -- ]
        if data.task then
            self.task = data.task
        end

        --任务（标识，参数，奖励）
        if data.taskList then
            self.taskList = data.taskList
        end

        if data.v then
            self.v = data.v
        end
    end
end
