acTjlbVoApi={
	
}

function acTjlbVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("tjlb")
end

function acTjlbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	acFFAcVoApi:updateShowState(vo)
end

function acTjlbVoApi:canReward()
	return false
end

function acTjlbVoApi:getGiftList(giftTb)
	local vo = self:getAcVo()
	local giftTbnew = {}
	for k , v in pairs(giftTb) do
		if v.openLv <= playerVoApi:getPlayerLevel() then
			-- 判定是否是gm开启 
			if v.isGMopen ~= nil and v.isGMopen == 1 then 
				if vo.gmGift ~= nil  and vo.gmGift[v.gfId] ~= nil then -- gm开启了
					if vo.gmGift[v.gfId].st < base.serverTime and base.serverTime < vo.gmGift[v.gfId].et then
						if v.preGfid ~= nil or vo.nextGfid ~= nil then--两个都不是直接判定有没有前置礼包或者后置礼包
							if vo.nextGfid ~= nil then --有后置
								if v.resetDays ~= nil then
									--插入
									table.insert(giftTbnew, v)
								else
									if v.limit == nil then
										--插入
										table.insert(giftTbnew, v)
									else
										if vo.record[v.gfId] == nil then
											--插入
											table.insert(giftTbnew, v)
										else
											if vo.record[v.gfId][3] < v.limit then 
												--插入
												table.insert(giftTbnew, v)
											end
										end
									end
								end
							end
							if v.preGfid ~= nil then
								if vo.record[v.preGfid] ~=nil and vo.record[v.preGfid][3] >= v.limit then
									if vo.record[v.gfId] == nil or (vo.record[v.gfId] ~= nil and vo.record[v.gfId][3] < v.limit) then
										--插入
										table.insert(giftTbnew, v)
									end
								end
							end
						else 
							if v.resetDays ~= nil then
								--插入
								table.insert(giftTbnew, v)
							else
								if v.limit == nil then
									--插入
									table.insert(giftTbnew, v)
								else
									if vo.record[v.gfId] == nil then
										--插入
										table.insert(giftTbnew, v)
									else
										if vo.record[v.gfId][3] < v.limit then 
											--插入
											table.insert(giftTbnew, v)
										end
									end
								end
							end
						end
					end
				end
			elseif v.activeId ~= nil then-- 判定 是否是活动联动
				if activityVoApi:checkActivityEffective(v.activeId, v) == true then
					if v.preGfid ~= nil or vo.nextGfid ~= nil then--两个都不是直接判定有没有前置礼包或者后置礼包
						if vo.nextGfid ~= nil then --有后置
							if v.resetDays ~= nil then
								--插入
								table.insert(giftTbnew, v)
							else
								if v.limit == nil then
									--插入
									table.insert(giftTbnew, v)
								else
									if vo.record[v.gfId] == nil then
										--插入
										table.insert(giftTbnew, v)
									else
										if vo.record[v.gfId][3] < v.limit then 
											--插入
											table.insert(giftTbnew, v)
										end
									end
								end
							end
						end
						if v.preGfid ~= nil then
							if (vo.record[v.preGfid] ~=nil and vo.record[v.preGfid][3] >= giftTb[k-1].limit) then--v.limit
								if v.limit == nil or (vo.record[v.gfId] == nil or (vo.record[v.gfId] ~= nil and vo.record[v.gfId][3] < v.limit)) then
									--插入
									table.insert(giftTbnew, v)
								elseif v.nextGfid == nil then --没有后置
									table.insert(giftTbnew, v)
								end
							end
						end
					else
						if v.resetDays ~= nil then
							if v.nextGfid == nil or (vo.record[v.gfId] == nil) or (v.limit == nil) or (v.limit and vo.record[v.gfId] and vo.record[v.gfId][3] < v.limit) then --插入
								table.insert(giftTbnew, v)
							else
							end
						else
							if v.limit == nil then
								--插入
								table.insert(giftTbnew, v)
							else
								if vo.record[v.gfId] == nil then
									--插入
									table.insert(giftTbnew, v)
								else
									if vo.record[v.gfId][3] < v.limit then 
										--插入
										table.insert(giftTbnew, v)
									end
								end
							end
						end
					end
				end
			elseif v.preGfid ~= nil then--两个都不是直接判定有没有前置礼包或者后置礼包
				if vo.record ~= nil and vo.record[v.preGfid] ~=nil and vo.record[v.preGfid][3] >= v.limit then
					if vo.record[v.gfId] == nil or (vo.record[v.gfId] ~= nil and vo.record[v.gfId][3] < v.limit) then
						--插入
						table.insert(giftTbnew, v)
					elseif v.nextGfid == nil then --有后置
						table.insert(giftTbnew, v)
					end
				end
			else  --三个都不是 直接插入
				if v.resetDays ~= nil then
					if v.nextGfid == nil or (vo.record[v.gfId] == nil) or (v.limit == nil) or (v.limit and vo.record[v.gfId] and vo.record[v.gfId][3] < v.limit) then --插入
						table.insert(giftTbnew, v)
					else
					end
				else
					if v.limit == nil then
						--插入
						table.insert(giftTbnew, v)
					else
						if vo.record[v.gfId] == nil then
							--插入
							table.insert(giftTbnew, v)
						else
							if vo.record[v.gfId][3] < v.limit then 
								--插入
								table.insert(giftTbnew, v)
							end
						end
					end
				end
			end
		end
	end
	return giftTbnew
end

function acTjlbVoApi:sortGiftList(giftTb)
	local vo = self:getAcVo()
	local tb = {}
	for k,v in pairs(giftTb) do
		if v.limit ~= nil and vo.record ~= nil and vo.record[v.gfId] ~= nil and vo.record[v.gfId][3] >= v.limit then   --限购并且卖完 就往后插 其余处理
			v.giftIndex = v.giftIndex + 3000
		elseif vo.record[v.gfId] ~= nil and vo.record[v.gfId][2] > vo.record[v.gfId][3] then
			v.giftIndex = v.giftIndex
		else
			v.giftIndex = v.giftIndex  + 1000
		end

		if v.showArea then
			if (v.showArea == 1 and G_isZhCN() == false) or (v.showArea == 2 and G_isGermony() == false) then
			else
				table.insert(tb, v)
			end
		else
			table.insert(tb, v)
		end
	end
    
    local function sortFun(a,b)
		return a.giftIndex < b.giftIndex
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断有没有可以领取的奖励
function acTjlbVoApi:checkHasReward()
	local hasR = false

	local vo = self:getAcVo()
	local cfg
    if vo and vo.acCfg then
        cfg = vo.acCfg
    else
        cfg = tjlbCfg.cfg1
    end

    local tabIndex = cfg.tabIndex[1]
    local rewardCfg = G_clone(cfg.shopList[tabIndex])

	local function checkFunc()
		for k, v in pairs(rewardCfg) do
			if v.rechargeCN > 0 then
				if vo.record and vo.record[v.gfId] ~= nil and vo.record[v.gfId][2] > vo.record[v.gfId][3] then -- 可以领取的
					if v.limit and vo.record[v.gfId][3] >= v.limit then -- 达到限购次数的
					else
						hasR = true
						do break end
					end
				end
			else -- 免费的
				if vo.record and vo.record[v.gfId] ~= nil then
					if vo.record[v.gfId][3] >= v.limit then
					else
						hasR = true
						do break end
					end
				end
			end
		end
	end
	if vo == nil then
		acFFAcVoApi:formatActivityListData()
		local function ttcallFun(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true and sData.data then
				vo = acFFAcVoApi:getActivityVo("tjlb")
				vo:updateSpecialData(sData.data)
				checkFunc()
			end
		end
		socketHelper:tjlb_refresh(ttcallFun)
	else
		checkFunc()
	end
	return hasR
end

--展示军团宝箱的内容
function acTjlbVoApi:showallianceBox(layerNum,gid)
	require "luascript/script/config/gameconfig/allianceGiftCfg"
	local vo = self:getAcVo()
	if vo.allianceBoxLv and vo.allianceBoxLv > 0 then
		local btnTb={{name=getlocal("confirm"),callback=function()end}}
		local sbReward
		for k, v in pairs(allianceGiftCfg.giftRewardList[gid]) do
			if v.lv == vo.allianceBoxLv then
				sbReward = FormatItem(allianceGiftCfg[v.rPool],nil,true)
			end
		end
		local titleStr=getlocal("alliance_gift_name_"..allianceGiftCfg.giftList[gid].quality)
		local desStr=getlocal("ac_mrthlb_lb8",{titleStr})
		bagVoApi:showPropDisplaySmallDialog(layerNum+1,sbReward,titleStr,desStr,btnTb)
	else
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb7"),nil,200)
	end
end

function acTjlbVoApi:setGiftInformation(tab,giftNums)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = zoneId.."@"..uid.."@".."tjlb".."@"..tab
	CCUserDefault:sharedUserDefault():setStringForKey(key, giftNums)
	CCUserDefault:sharedUserDefault():flush()	
end

function acTjlbVoApi:getGiftInformation(tab)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local key = zoneId.."@"..uid.."@".."tjlb".."@"..tab
	local giftNums = CCUserDefault:sharedUserDefault():getStringForKey(key)
	if giftNums ~= nil and giftNums ~= "" then
		return tonumber(giftNums)
	end
end



