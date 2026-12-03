acQcbsVoApi = {}

function acQcbsVoApi:getCfg()
	local vo = self:getVo()
	if vo and vo.acCfg then
		return vo.acCfg
	end
	require("luascript/script/config/gameconfig/qcbsCfg")
	return qcbsCfg.cfg1
end

function acQcbsVoApi:getAcVo()
	return self:getVo()
end

function acQcbsVoApi:getVo()
	-- if not self.vo then
	-- 	self.vo = activityVoApi:getActivityVo("qcbs")
	-- end
	-- return self.vo
	return activityVoApi:getActivityVo("qcbs")
end

function acQcbsVoApi:getVersion()
	local vo = self:getVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acQcbsVoApi:canReward()
	local vo = self:getVo()
	if (not vo) or (not vo.acCfg) then
		return false
	end
	if self:isCanCompose() then
		return true
	end
	if self:hasUnCompletedTradeCanGet() then
		return true
	end
	local myTrade = self:getMyTrade()
	if self:isHasTraded(myTrade) then
		return true
	end
	return false
end

function acQcbsVoApi:getFragNum(fkey)
	local arr = Split(fkey, "_")
	if #arr == 2 then
		fkey = arr[2]
	end
	local vo = self:getVo()
	if vo and vo[fkey] then
		return vo[fkey]
	end
	return 0
end

function acQcbsVoApi:getComposeFragCost(fkey)
	local vo = self:getVo()
	if not vo.fragc then
		vo.fragc = {}
		local fragItems = FormatItem(self:getCfg().frag)
		-- G_dayin(fragItems)
		for k, v in pairs(fragItems) do
			vo.fragc[v.key] = v.num
		end
	end
	return vo.fragc[fkey]
end

function acQcbsVoApi:hasFrag()
	local vo = self:getVo()
	for k = 1, 14 do
		if vo[string.format("f%d", k)] and tonumber(vo[string.format("f%d", k)]) > 0 then
			return true
		end
	end
	return false
end

function acQcbsVoApi:getActivePropInfo(key, pid)
    local arr = Split(key, "_")
    local activeKey, pid = arr[1], arr[2]

	local name = getlocal(string.format("ac_qcbs_name_%s", pid))
    local desc = string.format("ac_qcbs_desc_%s", pid)
    local pic = string.format("ac_qcbs_prop_%s.png", pid)
    local bgname = "Icon_BG.png"

    if pid == "bs" then
    	pic = "acQcbs_bs.png"
    end

    return {name = name, desc = desc, pic = pic, bgname = bgname}
end

function acQcbsVoApi:getFragIcon(fkey, num, size, isNoBg, isGray, callback)
    local fragIconSp = LuaCCSprite:createWithSpriteFrameName("BlackBg.png", function ()
    	if callback then
    		callback()
    	end
	end)
    fragIconSp:setContentSize(CCSizeMake(size, size))
    fragIconSp:setOpacity(0)

	local iconBg = G_addSp(fragIconSp, getCenterPoint(fragIconSp), "iconBg_blue.png", {anchorCcp = ccp(0.5,0.5), scale = size / 78, isgray = isGray})
	if isNoBg then
		iconBg:setOpacity(0)
	end

	local icon = G_addSp(iconBg, getCenterPoint(iconBg), string.format("ac_qcbs_prop_%s.png", fkey), {anchorCcp = ccp(0.5,0.5), isgray = isGray})
	icon:setScale((G_getW(iconBg) - 8) / G_getW(icon))

    num = "x"..FormatNumber(num)
    local numLb = G_addLb(fragIconSp, ccp(size - 5, 5), num, G_getLS(18, 18), {anchorCcp = ccp(1, 0), childNum = 2, tag = 102})
    local bgWidth, bgHeight = 0.6 * G_getW(icon), G_getH(numLb)
    -- local numBg = G_addSp(fragIconSp, ccp(size - 5, 5), "newBlackFadeBar.png", {anchorCcp = ccp(1, 0), tag = 101})
    -- numBg:setFlipX(true)
    -- numBg:setScaleX(bgWidth / numBg:getContentSize().width)
    -- numBg:setScaleY(bgHeight / numBg:getContentSize().height)

    return fragIconSp
end

--当前可合成七彩宝石的数量
function acQcbsVoApi:isCanCompose()
	local vo = self:getVo()
	local fid = "f1"
	local startNum = 2
	local endNum = 7
	if vo.appear == 2 then			--版本2 时间问题 shi上堆shi
		fid = "f8"
		startNum = 9
		endNum = 14
	end
	local cost = self:getComposeFragCost(fid)
	local num = self:getFragNum(fid)
	local cn = math.floor(num / cost)
	local composeNum = cn
	for k = startNum, endNum do
		fid = string.format("f%d", k)
		cost = self:getComposeFragCost(fid)
		num = self:getFragNum(fid)
		cn = math.floor(num / cost)
		if cn < composeNum then
			composeNum = cn
		end
	end
	if composeNum > 0 then
		return true, composeNum
	end
	return false, 0
end

--是否有未完成的交易返还的碎片（退出）
function acQcbsVoApi:hasUnCompletedTradeCanGet()
	local vo = self:getVo()
	if vo and vo.myTrade and vo.myTrade[7] and tonumber(vo.myTrade[7]) == 1 then
		return true
	end
	return false
end

function acQcbsVoApi:getMyTrade()
	local vo = self:getVo()
	if vo then
		return vo.myTrade or nil
	end
	return nil
end

--获取交易列表
function acQcbsVoApi:getTradeList()
	local vo = self:getVo()
	if vo then
		return vo.otherTrades or {}
	end
	return {}
end

function acQcbsVoApi:isHasTraded(trade)
	if (not trade) or (not next(trade)) then
		return false
	end
	--trade[5]接受者的uid
	if trade[5] and tonumber(trade[5]) ~= 0 then
		return true
	end
	return false
end

function acQcbsVoApi:sendRequest(cmd, args, callback)
	socketHelper:sendReq(string.format("active.qcbs.%s", cmd), args, function (fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			local params = {}
			if sData.data.qcbs then
				local vo = self:getVo()
				if sData.data.list then
					sData.data.qcbs.list = sData.data.list
				end
				if sData.data.pl then
					sData.data.qcbs.pl = sData.data.pl
				end
				if sData.data.up then
					sData.data.qcbs.up = sData.data.up
				end
				vo:updateSpecialData(sData.data.qcbs)

				if cmd == "cancel" or cmd == "receive" then
					vo.myTrade = nil
				elseif cmd == "accept" then
					if vo.otherTrades and next(vo.otherTrades) then
						local tb = {}
						for k, v in pairs(vo.otherTrades) do
							if v[1] == args.luid then

								local receive = {}
								receive.qcbs = {{}}
								receive.qcbs[1][""..v[3]]=1
								receive.qcbs[1].index=1
								FormatItem2(receive,true,true)
								-- local receiveFrag = FormatItem(receive)[1]
								-- -- local receiveFrag = getItemFromServer(string.format("active_qcbs_%s", v[3]), 1)
								-- G_showRewardTip({receiveFrag})
								-- table.remove(vo.otherTrades, k)
								table.insert(tb,k)
							end
						end
						for k,v in pairs(tb) do
							table.remove(vo.otherTrades,v)
						end
					end
				end
				--交换，取消，领取会影响碎片数量，需要刷新页面
				if cmd ~= "get" then
					eventDispatcher:dispatchEvent("qcbs.refresh")
				end
			end
			if sData.data.reward and next(sData.data.reward) then
				params.reward = sData.data.reward
				if cmd ~= "synthes" then
					-- local reward = FormatItem(params.reward)
                	-- G_takeReward(reward, sData.data, false)
					FormatItem2(sData.data.reward,true,true)
                else
                	local reward = FormatItem(params.reward)
                	G_showRewardTip(reward)
				end
			end
			if cmd == "getlog" and sData.data.log then
				params.logList = sData.data.log
			end
			if callback then
				callback(params)
			end
		else
			if (cmd == "cancel" or cmd == "accept") and callback and type(callback) == "function" then
				callback({ret = false})
			end
		end

	end)
end

function acQcbsVoApi:main(layerNum, ver)
    local vo = self:getVo()
    if not vo then
        return
    end
    if self:isEnd() == true then
        G_showTipsDialog(getlocal("acOver"))
        do return end
    end

    if playerVoApi:getPlayerLevel() < self:getCfg().lv then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {self:getCfg().lv}))
        do return end
    end

    local function showDialog()
        local acQcbsDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acQcbsDialog")
        local td = acQcbsDialog:create(layerNum)
        local titleStr = activityVoApi:getActivityNameByVer("qcbs", ver)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, titleStr, true, layerNum, nil, nil, 1)
        sceneGame:addChild(dialog, layerNum)

        local vo = self:getVo()
        G_dadianPlayerForOnce("acQcbs_playerNum", vo.st)
    end

    base:setNetWait()

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    LuaCCWebImage:createWithURL(G_downloadUrl("active/acQcbs_bg.jpg"), function ( ... )
        
        LuaCCWebImage:createWithURL(G_downloadUrl("active/acQcbs_banner.jpg"), function ( ... )
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            base:cancleNetWait()

            acQcbsVoApi:sendRequest("get", {}, function ( ... )
            	showDialog()
            end)
        end)
    end)
end

--交易列表页面
function acQcbsVoApi:showTradeListSmallDialog(layerNum)
	local acQcbsSmallDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acQcbsSmallDialog")
	acQcbsSmallDialog:showTradeListSmallDialog(layerNum)
end

--选择交易请求页面
function acQcbsVoApi:showTradeSelectConfirmSmallDialog(layerNum, callback)
	local acQcbsSmallDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acQcbsSmallDialog")
	acQcbsSmallDialog:showTradeSelectConfirmSmallDialog(layerNum, callback)
end

--确定交易请求页面
function acQcbsVoApi:showTradeConfirmSmallDialog(trade, callback, layerNum)
	local acQcbsSmallDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acQcbsSmallDialog")
	acQcbsSmallDialog:showTradeConfirmSmallDialog(trade, callback, layerNum)
end

--确定交易请求页面
function acQcbsVoApi:showUncompleteTradeRewardSmallDialog(trade, callback, layerNum)
	local acQcbsSmallDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acQcbsSmallDialog")
	acQcbsSmallDialog:showUncompleteTradeRewardSmallDialog(trade, callback, layerNum)
end

function acQcbsVoApi:getAcIconSp()
	return CCSprite:createWithSpriteFrameName("acQcbs_icon.png")
end

function acQcbsVoApi:addActivieIcon()
	spriteController:addPlist("public/activeCommonImage4.plist")
    spriteController:addTexture("public/activeCommonImage4.png")
end
function acQcbsVoApi:removeActivieIcon()
	spriteController:removePlist("public/activeCommonImage4.plist")
    spriteController:removeTexture("public/activeCommonImage4.png")
end

function acQcbsVoApi:getTimeStr(rankFlag)
--    local vo = self:getVo()
--     if vo then
--         return getlocal("activityCountdown")..":"..G_formatActiveDate(vo.et - base.serverTime)
--     end
--     return ""
	local vo = self.getVo()
	local str = ""
	if vo then
		if rankFlag == true then
			str = activityVoApi:getActivityTimeStr(vo.et-86400, vo.et)
		else
			str = activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
		end
	end
	return str
end

function acQcbsVoApi:isEnd()
	local vo = self:getVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acQcbsVoApi:clearAll()
	self.vo = nil
end