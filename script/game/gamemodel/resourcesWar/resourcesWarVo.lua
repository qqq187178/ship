resourcesWarVo={}
function resourcesWarVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.curMapIdx=nil
    self.curCellIdx=nil
    return nc
end

function resourcesWarVo:initWithData(data)
    if data and data.r then
        self.r=data.r
    end
    if data and data.w and data.w.group then
        self.w=data.w
        if data.w.group~=self.group then
            self.group=data.w.group --当前用第几套基础模版
            resourcesWarVoApi:randomMapCfg()
        end
    end

    if data and data.info then
        local info=data.info

        if info.times then
            self.times=info.times --剩余攻打次数
        end
        if info.lastfree then
            self.lastfree=info.lastfree --上次重置攻打次数时间
        end
        if info.buytimes then
            self.buytimes=info.buytimes --今日购买次数
        end
        if info.helper then
            self.helper=info.helper --游戏助手结束时间
        end

        if info.r then
            self.r=info.r --回收资源可否领取
        end

        if info.troops then
            self.tInfoTb=info.troops --{{地图号,图块索引,{}部队数据}}
            self.hasTroopsNum=0
            -- 找一个玩家当前的部队数据
            for k,v in pairs(self.tInfoTb) do
                resourcesWarVoApi:clearTroops(k)
                if v and v[1] then
                    self.hasTroopsNum=self.hasTroopsNum+1
                    resourcesWarVoApi:saveTroops(k, v[3])
                end
                if v and v[1] and v[2] and self.curMapIdx==nil then
                    self.curMapIdx=v[1]
                    self.curCellIdx=v[2]
                end
            end
        end

        eventDispatcher:dispatchEvent("resourceWar.refresh_mainUI")
    end

    if data and data.mList then
        self.mList=data.mList
        eventDispatcher:dispatchEvent("resourceWar.refresh_mainUI")
    end
end

function resourcesWarVo:getTroopsInfoTb()
	local troopsInfoTb={}
   	for k,v in pairs(self.tInfoTb) do
      if v[1] then
       		local hNum,lNum,mapCfg=resourcesWarVoApi:getCellIdByIdx(v[1], v[2])
       		table.insert(troopsInfoTb, {v[1], hNum, lNum, mapCfg, v[2]})
      else
          table.insert(troopsInfoTb, {})
      end
   	end
   	return troopsInfoTb
end



