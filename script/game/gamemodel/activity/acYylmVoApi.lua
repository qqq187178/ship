acYylmVoApi={}

function acYylmVoApi:getAcVo()
	return activityVoApi:getActivityVo("yylm")
end

function acYylmVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYylmVoApi:canReward()
	return false
end

function acYylmVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acYylmVoApi:isRewardTime()
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	return isRewardTime
end

-- 获取需要消耗的道具
function acYylmVoApi:getCostProp()
	local vo = self:getAcVo()
	return FormatItem(vo.acCfg.luckyPropC)[1]
end

-- 获取消耗道具当前的数量
function acYylmVoApi:getCostPropOwnNum()
    local num = 0
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local needProp = self:getCostProp()
		local function getNumCallBack(numTb)
			num = numTb[1]
		end
		G_getModuleNumByItemId({needProp},getNumCallBack)
	end
    return num
end

-- 刷新接口
function acYylmVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yylm_get(realSwitchSubTab)
end

-- 投放道具
function acYylmVoApi:put(num, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			local costProp = self:getCostProp()
			local id=(tonumber(costProp.key) or tonumber(RemoveFirstChar(costProp.key)))
            bagVoApi:useItemNumId(id,num)

            G_showTipsDialog(getlocal("acYylm_tipsPutSuccess", {num, costProp.name}))

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, false)
				-- 奖励提示处理 --
				local reward = FormatItem(sData.data.reward)
				local vo = self:getAcVo()
				local rateCfg = vo.acCfg.gemRate
				for i=1, #reward, 1 do
					if reward[i].type == "double112019" and string.find(reward[i].key, "a") ~= nil then
						local originNum = reward[i].num
						reward[i].num = originNum/rateCfg[reward[i].key]
					end
				end
				G_showRewardTip(reward,true)
				-- 奖励提示处理 --
			end

			self:updateData(sData.data)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yylm_put(num, requestCallBack)
end

function acYylmVoApi:showDialog(layerNum, closeCallFunc, titleKey)
	local acTitle="activity_yylm_title"
	if titleKey and titleKey ~= "" then
		acTitle = titleKey
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYylmDialog"
	local openDialog=acYylmDialog:new(closeCallFunc)
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

  --排行榜奖励预览
function acYylmVoApi:showRewardDialog(params)
	-- 奖励数据
	local vo = self:getAcVo()
	local rTb = {}
	for k, v in pairs(vo.acCfg["rewardList"]) do
		local temData = {rank={v.index}, r=v.r}
		table.insert(rTb, temData)
	end
	table.insert(rTb, {rank={7}, r=vo.acCfg["poolShow"]})
	-- 标题tb
	local titleTb={getlocal("ac_bbw_rank1"), getlocal("ac_bbw_rank2"), getlocal("ac_bbw_rank3"), getlocal("ac_bbw_rank4"), getlocal("ac_ftyx_lottery_record_reward_num4"), getlocal("ac_ftyx_lottery_record_reward_num5"),getlocal("acYylm_commonReward")}

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
	local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_jjhd_award"),
        noTouch = true,
        type = "yylm",
		rankList = rTb,
		titleTb = titleTb
    }
    td:init(initData)
end