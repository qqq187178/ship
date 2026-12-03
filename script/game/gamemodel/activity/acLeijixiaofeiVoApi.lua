
acLeijixiaofeiVoApi = {
	ranklist={},
	rank = nil,
	bigATb={},
}

function acLeijixiaofeiVoApi:setBig(idx,index)
	self.bigATb[idx]=index
end

function acLeijixiaofeiVoApi:getBig()
	return self.bigATb
end

function acLeijixiaofeiVoApi:getAcVo()
	return activityVoApi:getActivityVo("leijixiaofei")
end

function acLeijixiaofeiVoApi:canReward()
	--活动未结束，检查消费奖励能否领取
	if self:acIsStop()==false then
		local vo = self:getAcVo()
		local cfg=vo.cost
		if cfg then
			for k,v in pairs(cfg) do
				local curN = self:getScore()
				local targetNum = v
				if curN>=targetNum and self:getNumByIdx(k)==nil then
					return true
				end
			end
		end
	else
		if self:rankCanReward()==true then
			return true
		end
	end
	
	return false
end

function acLeijixiaofeiVoApi:takeHeroOrder( id )
	if id  then
		local heroId = heroCfg.soul2hero[id]
		if heroId then
			local orderId = heroListCfg[heroId]["fusion"]["p"]
			return heroId,orderId
		end
		
	end
	return nil
end

function acLeijixiaofeiVoApi:getTimeStr()
	local vo=self:getAcVo()
	local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	return timeStr
end
function acLeijixiaofeiVoApi:getRewardTimeStr( )
	local vo  = self:getAcVo()
	local reTimeStr = activityVoApi:getActivityRewardTimeStr(vo.et-86400,60,86400)
	return reTimeStr
end

function acLeijixiaofeiVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acLeijixiaofeiVoApi:isSearchToday()
	local vo=self:getAcVo()
	if self:checkCanSearch() and G_isToday(vo.lastTime)==false then
		return false
	end
	return true
end

function acLeijixiaofeiVoApi:getScore()
	local vo = self:getAcVo()
	local score = 0
	if vo.score then
		score = vo.score
	end
	return score
end

function acLeijixiaofeiVoApi:setScore(score)
	local vo = self:getAcVo()
	if score then
		if vo.score then
			vo.score = vo.score+score
		end
	end
end

function acLeijixiaofeiVoApi:getLimitScore()
	local vo = self:getAcVo()
	if vo.scoreLimit then
		return vo.scoreLimit
	end
end

function acLeijixiaofeiVoApi:setLastTime(time)
	local vo = self:getAcVo()
	vo.lastTime = time
end

function acLeijixiaofeiVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLeijixiaofeiVoApi:setRanklist(list)
	self.ranklist={}
	if list then
		self.ranklist=list
	end
end

function acLeijixiaofeiVoApi:getRanklist()
	return self.ranklist
end

function acLeijixiaofeiVoApi:setRank(rank)
	self.rank = rank
end

function acLeijixiaofeiVoApi:getRank()
	if self.rank and self.rank > 0 then
		return self.rank
	else
		return nil
	end
end

function acLeijixiaofeiVoApi:getrankReward()
	local vo = self:getAcVo()
	if vo.rankReward then
		return vo.rankReward
	end
	return {}
end

function acLeijixiaofeiVoApi:getAcCfg()
	local vo = self:getAcVo()
	if vo.reward then
		return vo.reward
	end
	return {}
end

function acLeijixiaofeiVoApi:getNumByIdx(idx)
	idxs = tostring(idx)
	local vo = self:getAcVo()
	
	if vo.drawList and vo.drawList[idxs] then
		return vo.drawList[idxs]
	end
	return nil
end

function acLeijixiaofeiVoApi:getTargetNumByIdx(idx)
	local vo = self:getAcVo()
	if vo.cost and vo.cost[idx] then
		return vo.cost[idx]
	end
	return 0
end

function acLeijixiaofeiVoApi:getrewardlist()
	local vo = self:getAcVo()
	if vo.rewardlist then
		return vo.rewardlist
	end
	return {}
end

function acLeijixiaofeiVoApi:isReceive()
	local vo = self:getAcVo()
	return vo.isReceive
end

function acLeijixiaofeiVoApi:setReceive(receive)
	local vo = self:getAcVo()
    vo.isReceive=receive
end

function acLeijixiaofeiVoApi:rankCanReward()
	local vo=self:getAcVo()
	if vo and vo.isReceive~=1 and self:acIsStop()==true and activityVoApi:isStart(vo) then
        local limitScore = self:getLimitScore()
		if vo.score and limitScore and vo.score>=limitScore then
			if self.ranklist and SizeOfTable(self.ranklist)>0 then
				for k,v in pairs(self.ranklist) do
					if v and v[1] and tonumber(v[1])==playerVoApi:getUid() then
						return tonumber(k) or 0
					end
				end
			end
		end
	end
	return 0
end

function acLeijixiaofeiVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acLeijixiaofeiVoApi:checkCanSearch()
	local vo=self:getAcVo()
	if self:acIsStop()==false and activityVoApi:isStart(vo) then
		return true
	end
	return false
end

function acLeijixiaofeiVoApi:clearAll()
	self.ranklist={}
	self.rank = nil
	self.bigATb={}
end

-- item 格式整理之后的奖励对象  size 图片的大小，如100  isShowInfo 是否显示详细信息面板（true or false）layerNum 图标要放置的面板的layerNum, callback回调 
function acLeijixiaofeiVoApi:getItemIcon(item,size,isShowInfo,layerNum,callback)
    if item then
        local iconSize=100
        if size then
            iconSize=size
        end

        local function showInfoHandler(hd,fn,idx)

            callback(hd,fn,idx)
        end

        local icon
        if item.type=="h" then
            if item.eType=="h" then
                local productOrder=item.num
                icon = heroVoApi:getHeroIcon(item.key,productOrder,true,showInfoHandler)
                item.num=1
            else
                icon = heroVoApi:getHeroIcon(item.key,1,false,showInfoHandler)
            end
        elseif item.type and item.type=="e" then
            if item.eType then
                if item.eType=="a" then
                    icon = accessoryVoApi:getAccessoryIcon(item.key,iconSize/100*80,iconSize,showInfoHandler)
                elseif item.eType=="f" then
                    icon = accessoryVoApi:getFragmentIcon(item.key,iconSize/100*80,iconSize,showInfoHandler)
                elseif item.pic and item.pic~="" then
                    icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
                end
            end
        elseif item.equipId then
            local eType=string.sub(item.equipId,1,1)
            if eType=="a" then
                icon = accessoryVoApi:getAccessoryIcon(item.equipId,iconSize/100*80,iconSize,showInfoHandler)
            elseif eType=="f" then
                icon = accessoryVoApi:getFragmentIcon(item.equipId,iconSize/100*80,iconSize,showInfoHandler)
            elseif eType=="p" then
                icon = LuaCCSprite:createWithSpriteFrameName(accessoryCfg.propCfg[award.equipId].icon,showInfoHandler)
            end
        elseif item.pic and item.pic~="" then
            if item.key == "energy" then
                icon = GetBgIcon(item.pic,showInfoHandler)
            else
                icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            end
        end
        if icon then
            local scale=iconSize/icon:getContentSize().width
            icon:setScale(scale)
            return icon, scale
        end
        return nil
    end
    return nil
end





