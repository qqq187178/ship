acWlzcmVo = activityVo:new()

function acWlzcmVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acWlzcmVo:updateSpecialData(data)
	
    if data.cfg then
        self.version=data.cfg
    end
    --配置
    if data.rechargeNum then
        self.rechargeNum=data.rechargeNum
    end
    if data.showPoint then
        self.showPoint=data.showPoint
    end
    if data.taskList then
        self.taskList=data.taskList
    end

    --数据
    --累计充值金额
    if data.gems then
        self.gem=data.gems
    end
    --已完成任务
    if data.finish then
        self.task=data.finish
    end
end