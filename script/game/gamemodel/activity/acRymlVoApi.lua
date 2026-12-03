acRymlVoApi={
}

function acRymlVoApi:getAcVo()
	return activityVoApi:getActivityVo("ryml")
end

function acRymlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRymlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

-- 0未解锁 1充值未领取 2充值已经领取，但还有领取 3都领取完了
function acRymlVoApi:getLockState()
	local vo=self:getAcVo()
	if vo.g[1]==vo.b[1] and vo.g[2]==vo.b[2] and vo.lk==1 then
		return 3
	elseif vo.b[1]==0 and vo.b[2]==0 then
		return 0
	elseif vo.b[1]+vo.b[2]>1 then
		return 2
	else
		return 1
	end
end

function acRymlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRymlVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local drawedLv=0

	if vo.score==nil or vo.g==nil then
		return false
	end

	for k,v in pairs(cfg.gradeList) do
		if vo.score>=v.exp then
			drawedLv=v.grade
			if vo.lv[k][1]==0 and v.reward1==nil then
				vo.lv[k][1]=1
			end
		end
	end

	for k,v in pairs(vo.lv) do
		if k<=drawedLv then
			if v[1]==0 then
				-- print("~~~acRymlVoApi:canReward: ", k,drawedLv,v[1])
				return true
			end
			if v[2]==0 and (vo.g[1]>0 or vo.g[2]>0) then
				-- print("~~~acRymlVoApi:canReward: ", k,drawedLv,v[2],vo.g[1],vo.g[2])
				return true
			end
		end
	end

	return false
end

function acRymlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRymlVoApi:getLevel()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	local curLevel=0
	local curMaxNum=cfg.gradeList[1].exp
	local len=#cfg.gradeList
	for k,v in pairs(cfg.gradeList) do
		if vo.score>=v.exp then
			curLevel=v.grade
			local curIdx=math.min(len,k+1)
			curMaxNum=cfg.gradeList[curIdx].exp
		end
	end
	return curLevel,curMaxNum
end

--获得当前所在等级升级到下一级所需要增加的经验和已经增加的经验
function acRymlVoApi:getCurNums()
	local vo=self:getAcVo()
	local cfg=vo.acCfg

	--需要增加的经验
	local curMaxNum=cfg.gradeList[1].exp
	--已经增加的经验
	local curNum = vo.score

	local len=#cfg.gradeList
	for k,v in pairs(cfg.gradeList) do
		if vo.score>=v.exp then
			local curIdx=math.min(len,k+1)
			if k == len then
                curMaxNum=v.exp - cfg.gradeList[k-1].exp
				curNum = vo.score - cfg.gradeList[k-1].exp
			else
				curMaxNum=cfg.gradeList[k+1].exp - v.exp
				curNum = vo.score - v.exp
			end
		end
	end
	return curNum,curMaxNum
end

--是否已解锁荣耀
function acRymlVoApi:checkIfUnlock()
	local vo=self:getAcVo()
	if vo.lk==1 then
	    return true
	end
	return false
end

function acRymlVoApi:getShowList(index)
	local vo=self:getAcVo()
	if vo.acCfg and vo.acCfg.showList and index > 0 and index <= SizeOfTable(vo.acCfg.showList) then
	    return FormatItem(vo.acCfg.showList[index].reward,nil,true)
	end
	return {}
end

