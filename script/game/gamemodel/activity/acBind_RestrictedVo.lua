acBind_RestrictedVo=activityVo:new()

function acBind_RestrictedVo:updateSpecialData(data)
    if self.props == nil then
        self.props = {}
    end
	if data.props ~= nil then
    	self.props = data.props
    end

    if self.maxCount ==nil then
        self.maxCount = {}
    end
    if data.maxCount ~= nil then
    	self.maxCount = data.maxCount
    end
    if data.version ~= nil then
        self.version = data.version 
    end

    --特效显示配置
    if self.flick == nil then
      self.flick = {}
    end

    if data.flick ~= nil then
      self.flick = data.flick
    end

    -- t --上一次充值当天凌晨的时间戳
    -- v -- 当日购买商品的数量信息
    if G_isToday(self.t) == true then
       self.refreshTs = G_getWeeTs(self.t)+86400  -- 刷新时间（比如排行结束时间，可能与st 或 et 有关系 ，所以有可能写到updateData里)
    else
       self.t = G_getWeeTs(base.serverTime)
       self.v = {}
       self.refreshTs = G_getWeeTs(base.serverTime)+86400  -- 刷新时间（比如排行结束时间，可能与st 或 et 有关系 ，所以有可能写到updateData里)
    end
    self.refresh = false --排行榜结束排名后是否已刷新过数据
end

function acBind_RestrictedVo:initRefresh()
    self.needRefresh = true -- 排行榜结束排名后是否需要刷新数据（比如排行结束后）   这里是从前一天到第二天时需要刷新数据
end