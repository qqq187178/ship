acJrhdVo = activityVo:new()

function acJrhdVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.currank=0
    return nc
end

--解析来自服务器的活动配置数据
function acJrhdVo:updateSpecialData(data)
    -- 配置
    if data._activeCfg then
        self.acCfg=G_clone(data._activeCfg)
        self.taskList=self.acCfg.rewardTb.taskList
        self.rankList=self.acCfg.rewardTb.rankList
        self.pool1=self.acCfg.rewardTb.pool1
        self.pool2=self.acCfg.rewardTb.pool2
        self.pool3=self.acCfg.rewardTb.pool3
    end
    
	-- if data.rLimit then
    --     self.rLimit=data.rLimit
    -- end
    -- if data.rNumLimit then
    --     self.rNumLimit=data.rNumLimit
    -- end
    -- if data.rGetLimit then
    --     self.rGetLimit=data.rGetLimit
    -- end
    -- if data.section then
    --     self.section=data.section
    -- end
    -- if data.rewardTb then
    --     self.pool1=data.rewardTb.pool1
    --     self.pool2=data.rewardTb.pool2
    --     self.pool3=data.rewardTb.pool3
    --     self.taskList=data.rewardTb.taskList
    --     self.rankList=data.rewardTb.rankList
    -- end
    if data.sharenum then
        self.sharenum=data.sharenum
    end
    -- if data.shareGetLimit then
    --     self.shareGetLimit=data.shareGetLimit
    -- end


	-------
    if data.shareDrawEdNum then
        self.shareDrawEdNum=data.shareDrawEdNum
    end
    if data.task then
        self.task=data.task
    end
    if data.rankingList then
        self.rankingList=data.rankingList

        for k,v in pairs(data.rankingList) do
            if tonumber(v[1])==tonumber(playerVoApi:getPlayerAid()) then
                self.currank=k
            end
        end
    end
    if data.rw then
        self.rw=data.rw
    end
    if data.rt then
        self.rt=data.rt
    end
    if data.score then
        self.score=data.score
    end
    if data.jrhd_a1 then
        self.jrhd_a1=data.jrhd_a1
    end
    if data.jrhd_a2 then
        self.jrhd_a2=data.jrhd_a2
    end
    if data.jrhd_a3 then
        self.jrhd_a3=data.jrhd_a3
    end
    if data.flowers then
        self.flowers=data.flowers
    end
    if data.pscore then
        self.pscore=data.pscore
    end
    if data.colorNeed then
        self.colorNeed=data.colorNeed
    end
    if data.getnum then
        self.getnum=data.getnum
    end
    if data.daynum then
        self.daynum=data.daynum
    end

end