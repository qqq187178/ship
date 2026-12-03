
dailyActivityVoApi=
{

	functionKeys=nil,	--活动对应的功能key	
	allActivity={},
	newAcNums=nil,
    require "luascript/script/game/gamemodel/dailyActivity/dailyActivityVo",
}

function dailyActivityVoApi:updateFunctionKeys()
	self.functionKeys={"signTotal","xxl","weChatPublic","vipshop2","nhsc","ttjj","miniGame","fleetgo","dnews","repairShipDis","rpShop","boss","dailychoice","drew","pFreeGift","recruit"}
	-- print("dailyNewsVoApi:hasData() 111",dailyNewsVoApi:hasData())
	if dailyNewsVoApi and dailyNewsVoApi.hasData and dailyNewsVoApi:hasData()==true then
	else
		for k,v in pairs(self.functionKeys) do
			if v=="dnews" then
				table.remove(self.functionKeys,k)
				break
			end
		end
	end
end

function dailyActivityVoApi:formatData(data)
	self:updateFunctionKeys()
	local sortFlag=false
	for k,fKey in pairs(self.functionKeys) do
		if(self:checkOpen(fKey)) then
			local vo=self:getActivityVo(fKey)
			if(vo==nil)then
				sortFlag=true
				self:requireByType(fKey)
				vo=self:getVoByType(fKey):new(fKey)
				-- if fKey=="drew1" and (vo.flag==false or vo.isReceive==true or base.meirilingjiangNoon==1) then
				-- elseif fKey=="drew2" and (vo.flag==false or vo.isReceive==true or base.meirilingjiangNight==1) then
				if fKey == "drew" then
					
					local noonHideFlag = (vo.noonFlag == false or vo.isReceive_noon == true or receiverewardVoApi:getFlag(1)==1)
					local nightHideFlag = (vo.nightFlag == false or vo.isReceive_night == true or receiverewardVoApi:getFlag(2)==1)
					if noonHideFlag == true and nightHideFlag == true then
					else
						table.insert(self.allActivity,vo)
					end
				else
					table.insert(self.allActivity,vo)
				end
				
			end
			if(data and data[fKey])then
				sortFlag=true
				vo:updateData(data[fKey])
			end
		end
	end

	-- if(sortFlag)then
		self:sortActivity()
	-- end
end

function dailyActivityVoApi:formatActivityListData(data)
	self:updateFunctionKeys()
	for k,fKey in pairs(self.functionKeys) do
		if self:checkOpen(fKey) or (fKey=="nhsc" and data[fKey]) then
			local vo=self:getActivityVo(fKey)
			if(vo==nil)then
				self:requireByType(fKey)
				vo=self:getVoByType(fKey):new(fKey)
                -- if fKey=="drew1" and (vo.flag==false or vo.isReceive==true or base.meirilingjiangNoon==1) then
                -- elseif fKey=="drew2" and (vo.flag==false or vo.isReceive==true or base.meirilingjiangNight==1) then
				if fKey == "drew" then
					local noonHideFlag = (vo.noonFlag == false or vo.isReceive_noon == true or receiverewardVoApi:getFlag(1)==1)
					local nightHideFlag = (vo.nightFlag == false or vo.isReceive_night == true or receiverewardVoApi:getFlag(2)==1)
					if noonHideFlag == true and nightHideFlag == true then
					else
						table.insert(self.allActivity,vo)
					end
                else
                    table.insert(self.allActivity,vo)
                end

			end
			if(data and data[fKey])then
				vo:updateData(data[fKey])
			end
		end
	end
end

function dailyActivityVoApi:checkOpen(type)
	if type=="miniGame" then
		return miniGameVoApi:checkOpen()
	end
	if type=="dybjj" and playerVoApi:getPlayerLevel()<35 then
		return false
	elseif(base[type]==1) or (type=="fleetgo" and base.fleetgo==1) or (type=="recruit" and base.recruit>0) then
		return true
	elseif type == "drew" then
		return (base["drew1"]==1) or (base["drew2"]==1) 
	elseif type=="xxl" and base.sxrpg==1 and playerVoApi:getPlayerLevel()>=30 and base.sxrpgopen then
		return true
	elseif type=="gpsj" and (taskVoApi:checkIsShowDailyTaskNew()==true) then
		return acGpsjVoApi:isOpen()
	elseif type=="weChatPublic" then
		if base.weChatPublicSwitch and base.weChatPublicSwitch>0 then
			return true
		else
			return false
		end
	elseif type == "signTotal" then
		if signTotalVoApi and signTotalVoApi:checkIfOpen() == true then
			return true
		else
			return false
		end
	end
end

function dailyActivityVoApi:getActivityVo(key)
	for k,vo in pairs(self.allActivity) do
		if(vo and vo.type==key)then
			return vo
		end
	end
	return nil
end

function dailyActivityVoApi:deleteActivityVo(key)
	local num=nil
	for k,vo in pairs(self.allActivity) do
		if(vo and vo.type==key)then
			num=k
			break
		end
	end
	if num~=nil then
		table.remove(self.allActivity,num)
	end
end


function dailyActivityVoApi:requireByType(aType)
	if aType == "rpShop" then
		require "luascript/script/game/gamemodel/rpshop/rpShopVoApi"
		require "luascript/script/game/gamemodel/rpshop/rpShopVo"
    elseif aType == "boss" then
		require "luascript/script/game/gamemodel/Boss/BossBattleVoApi"
		require "luascript/script/game/gamemodel/Boss/BossBattleVo"
	elseif aType == "dailychoice" then
		require "luascript/script/game/gamemodel/dailyAnswer/dailyAnswerVo"
		require "luascript/script/game/gamemodel/dailyAnswer/dailyAnswerVoApi"
	-- elseif aType == "drew1" then
	-- 	require "luascript/script/game/gamemodel/receiveReward/receivereward1VoApi"
	-- 	require "luascript/script/game/gamemodel/receiveReward/receivereward1Vo"
	-- elseif aType == "drew2" then
	-- 	require "luascript/script/game/gamemodel/receiveReward/receivereward2VoApi"
	-- 	require "luascript/script/game/gamemodel/receiveReward/receivereward2Vo"
	elseif aType == "drew" then
		-- require "luascript/script/game/gamemodel/receiveReward/receiverewardVoApi"
		require "luascript/script/game/gamemodel/receiveReward/receiverewardVo"
	elseif aType=="dnews" then
		require "luascript/script/config/gameconfig/dailyNewsCfg"
        require "luascript/script/game/gamemodel/dailyNews/dailyNewsVo"
        require "luascript/script/game/gamemodel/dailyNews/dailyNewsVoApi"
    elseif aType =="repairShipDis" then
    	require "luascript/script/game/gamemodel/repairShipDis/repairShipDisVoApi"
		require "luascript/script/game/gamemodel/repairShipDis/repairShipDisVo"
	elseif aType=="fleetgo" then
        require "luascript/script/game/gamemodel/fleetgo/fleetgoVo"
        require "luascript/script/game/gamemodel/fleetgo/fleetgoVoApi"
    elseif aType=="xxl" then
        require "luascript/script/game/xxl/xxlVo"
        require "luascript/script/game/xxl/xxlVoApi"
    elseif aType=="miniGame" then
    	require "luascript/script/game/gamemodel/dailyActivity/miniGameVo"
    elseif aType=="ttjj" then
        require "luascript/script/game/gamemodel/activity/acTtjjVo"
        require "luascript/script/game/gamemodel/activity/acTtjjVoApi"
    elseif aType=="nhsc" then
    	require "luascript/script/game/gamemodel/activity/acNhscVo"
        require "luascript/script/game/gamemodel/activity/acNhscVoApi"
    elseif aType=="vipshop2" then
    	require "luascript/script/game/gamemodel/activity/acVipShop2Vo"
        require "luascript/script/game/gamemodel/activity/acVipShop2VoApi"
    elseif aType=="recruit" then
    	require "luascript/script/game/gamemodel/activity/acRecruitVo"
        require "luascript/script/game/gamemodel/activity/acRecruitVoApi"
    elseif aType=="dybjj" then
    	require "luascript/script/game/gamemodel/activity/acDybjjVo"
		require "luascript/script/game/gamemodel/activity/acDybjjVoApi"
	elseif aType=="gpsj" then
    	require "luascript/script/game/gamemodel/activity/acGpsjVo"
	elseif aType == "signTotal" then
		require "luascript/script/game/gamemodel/sign/newSignVo"
	end
end

--对所有活动进行排序, 激活的活动排在未激活的前面, 状态相同的按照functionKeys的先后顺序排 
function dailyActivityVoApi:sortActivity()
	local function sortFunc(a,b)
		if(a==true and b==false)then
			return true
		elseif(a==false and b==true)then
			return false
		else
			local length=#(self.functionKeys)
			for i=1,length do
				if(self.functionKeys[i]==a.type)then
					return true
				elseif(self.functionKeys[i]==b.type)then
					return false
				end
			end
		end
	end
	table.sort(self.allActivity,sortFunc)
end

function dailyActivityVoApi:getVoByType(aType)
	if(aType=="rpShop")then
		return rpShopVo
    elseif(aType=="boss")then
		return BossBattleVo
	elseif (aType=="dailychoice") then		
		return dailyAnswerVo
	-- elseif (aType == "drew1") then
	-- 	return receivereward1Vo
	-- elseif (aType == "drew2") then
	-- 	return receivereward2Vo
	elseif (aType == "drew") then
		return receiverewardVo
	elseif (aType == "repairShipDis") then
		return repairShipDisVo
	elseif(aType=="fleetgo")then
		return fleetgoVo
	elseif(aType=="xxl")then
		return xxlVo
	elseif(aType=="miniGame")then
		return miniGameVo
	elseif(aType=="ttjj")then
		return acTtjjVo
	elseif(aType=="nhsc")then
		return acNhscVo
	elseif(aType=="vipshop2")then
		return acVipShop2Vo
	elseif(aType=="recruit")then
		return acRecruitVo
	elseif(aType=="dybjj")then
		return acDybjjVo
	elseif(aType=="gpsj")then
		return acGpsjVo
	elseif (aType=="signTotal") then
		return newSignVo
	end

	return dailyActivityVo
end

function dailyActivityVoApi:getActivityNum()
	return #(self.allActivity)
	-- local showTb = self:getAllActivity()
	-- return #showTb
end

function dailyActivityVoApi:getAllActivity()
	return self.allActivity
	-- local showTb = {}
	-- for k, v in pairs(self.allActivity) do
	-- 	if v.type ~= "gpsj" and v.type ~= "dybjj" then
	-- 		table.insert(showTb, k)
	-- 	end
	-- end
	-- return showTb
end

function dailyActivityVoApi:showDialog(index,layerNum,isInfoBtn,callFunc)
	local vo=self.allActivity[index]
	if(vo.type=="rpShop")then
		rpShopVoApi:showShop(layerNum)
    elseif(vo.type=="boss")then
		BossBattleVoApi:showShop(layerNum)
	elseif vo.type=="dnews" then
		if isInfoBtn==true then
			dailyNewsVoApi:showDailyNewsInfoSmallDialog(layerNum)
		else
			dailyNewsVoApi:showDailyNewsDialog(layerNum)
		end
	elseif vo.type=="pFreeGift" then
		require "luascript/script/game/scene/gamedialog/activityAndNote/publicFreeGiftDialog"
		local dd = publicFreeGiftDialog:new()
		local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("publicNumber_freeGift"),false,layerNum)
		sceneGame:addChild(vd,layerNum)
	elseif(vo.type=="dailychoice")then
		dailyAnswerVoApi:showShop(layerNum)

	-- elseif vo.type=="drew1" then
	-- 	receivereward1VoApi:showShop(layerNum)
	-- elseif vo.type=="drew2" then
	-- 	receivereward2VoApi:showShop(layerNum)
	elseif vo.type=="drew" then -- 领取体力
		receiverewardVoApi:showShop(layerNum, callFunc)
	elseif vo.type == "repairShipDis" then
		repairShipDisVoApi:showDialog(layerNum)
	elseif vo.type=="fleetgo" then
		local function fleetgoRefreshCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print_r(sData,"fleetgo_refresh")
                local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
                acVo:updateData(sData.data)

                if(playerVoApi:getPlayerLevel()<acVo.levelLimit)then
                	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("fleet_go_level_notice"),30)
                else
                	G_closeAllCommonDialog()

                	require "luascript/script/game/scene/gamedialog/fleetgo/fleetgoDialog"
				    local td = fleetgoDialog:new()
				    local tabTb = {}
				    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("fleet_go_title"),true,layerNum + 1)
				    sceneGame:addChild(dialog,layerNum)
                end 
            end
        end
		socketHelper:fleetgo_refresh(fleetgoRefreshCallback)
	elseif vo.type=="xxl" then
		require "luascript/script/game/xxl/xxlDialog"
        xxlDialog:showDialog(layerNum)
	elseif vo.type=="miniGame" then
		miniGameVoApi:showCenterDialog(layerNum)
	elseif vo.type=="ttjj" then
		local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local acVo = dailyActivityVoApi:getActivityVo("ttjj")
                acVo:updateData(sData.data)

            	require "luascript/script/game/scene/gamedialog/activityAndNote/acTtjjDialog"
			    local td = acTtjjDialog:new()
			    local tabTb = {}
			    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_ttjj_title"),true,layerNum + 1)
			    sceneGame:addChild(dialog,layerNum)
            end
        end
		socketHelper:dailyactive_ttjj(ttcallFun)
	elseif vo.type=="nhsc" then
		acNhscVoApi:showDialog(layerNum)
	elseif vo.type=="vipshop2" then
		if supplyShopVoApi:checkSwitchOpen() == true then
			if supplyShopVoApi:checkLvEnough(true) == true then
				supplyShopVoApi:showMainDialog(layerNum, 2)
			else
				supplyShopVoApi:showMainDialog(layerNum, 1)
			end
		else
			acVipShop2VoApi:showDialog(layerNum)
		end
	elseif vo.type=="recruit" then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acRecruitDialog"
		acRecruitDialog:showDialog(layerNum)
	elseif vo.type=="weChatPublic" then
		self:showWeChatPublicDialog(layerNum)
	elseif vo.type=="dybjj" then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acDybjjDialog"
		acDybjjDialog:showDialog(layerNum)
	elseif vo.type=="gpsj" then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acGpsjDialog"
		acGpsjDialog:showDialog(layerNum)
	elseif vo.type == "signTotal" then
		signTotalVoApi:showDialog(layerNum)
	end
end

function dailyActivityVoApi:oneCanReward()
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
        self:updateShowState(v)
		if v.canRewardFlag == true then
			return true
		end
	end
	return false
end

function dailyActivityVoApi:getNewAcNum()
	return self.newAcNums or 0
end

function dailyActivityVoApi:setNewAcNum(num)
	self.newAcNums = num
end

--显示时间00:00~23:59
function dailyActivityVoApi:getTimeStr(isWeekend,st,et)
    local startTime=0
    local endTime=86400-1
    local timeStr = G_getTimeStr(startTime,2).."~"..G_getTimeStr(endTime,2)
    if st and et then
        if type(st)=="number" and type(et)=="number" then
            startTime=st-G_getWeeTs(st)
            endTime=et-G_getWeeTs(et)
            timeStr = G_getTimeStr(startTime,2).."~"..G_getTimeStr(endTime,2)
        elseif type(st)=="table" and type(et)=="table" then
            local time1 = string.format("%02d:%02d",st[1],st[2])
            local time2 = string.format("%02d:%02d",et[1],et[2])
            timeStr = string.format("%s~%s",time1,time2)
        end 
    end
    if isWeekend==true then
        timeStr=timeStr..getlocal("dailyActivity_weekend_time")
    end
    return timeStr
end

function dailyActivityVoApi:getCanRewardNum()
    local voTb=self:getAllActivity()
    local num = 0
	for k,v in pairs(voTb) do
        self:updateShowState(v)
		if v.canRewardFlag == true then
			num = num + 1
		end
	end
	return num
end

-- 执行一些可能改变用户领奖状态的操作后调用刷新当前状态
function dailyActivityVoApi:updateShowState(vo)
	if vo == nil then
		do
		  return
		end
	end

	local canReward = vo:canReward()
	if canReward ~= vo.canRewardFlag then
	   vo.canRewardFlag = canReward
       vo.stateChanged = true
	end
end

-- 有一个或多个活动改变了显示状态
function dailyActivityVoApi:getOneChangeState()
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
		if v and v.stateChanged and v.stateChanged == true then
			return true
		end
	end
	return false
end

-- flag 1:add 2 remove
function dailyActivityVoApi:addOrRemvoeIcon(flag)
    if not self.allActivity then
        do return end
    end
    for k,v in pairs(self.allActivity) do
        if v then
            if (v.type=="dnews") then
		        if flag==1 then
		            spriteController:addPlist("public/activeCommonImage1.plist")
				    spriteController:addTexture("public/activeCommonImage1.png")
		        else
		            spriteController:removePlist("public/activeCommonImage1.plist")
				    spriteController:removeTexture("public/activeCommonImage1.png")
		        end
		    elseif (v.type=="nhsc") then
		        if flag==1 then
		            spriteController:addPlist("public/acNhsc.plist")
				    spriteController:addTexture("public/acNhsc.png")
		        else
		            spriteController:removePlist("public/acNhsc.plist")
				    spriteController:removeTexture("public/acNhsc.png")
		        end
		    elseif v.type=="ttjj" then
		    	if flag==1 then
		    		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		            spriteController:addPlist("public/acttjj.plist")
			        spriteController:addTexture("public/acttjj.png")
			        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		        else
				    spriteController:removePlist("public/acttjj.plist")
			        spriteController:removeTexture("public/acttjj.png")
			    end
		    elseif v.type =="vipshop2" then
		    	if flag==1 then
		    		spriteController:addPlist("public/vipShop2Images.plist")
				    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
				    spriteController:addPlist("public/aczglb.plist")
				    spriteController:addTexture("public/aczglb.png")
		    	else
			        spriteController:removePlist("public/vipShop2Images.plist")
				    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
				    spriteController:removePlist("public/aczglb.plist")
				    spriteController:removeTexture("public/aczglb.png")
		    	end
		    elseif v.type=="recruit" then
		    	if flag==1 then
		    		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		            spriteController:addPlist("public/acrecruit/acRecruit.plist")
		            spriteController:addTexture("public/acrecruit/acRecruit.png")
			        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		        else
				    spriteController:removePlist("public/acrecruit/acRecruit.plist")
			        spriteController:removeTexture("public/acrecruit/acRecruit.png")
		        end
		    elseif v.type=="dybjj" then
		    	if flag==1 then
		    		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		            spriteController:addPlist("public/acdybjj.plist")
		            spriteController:addTexture("public/acdybjj.png")
			        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		        else
				    spriteController:removePlist("public/acdybjj.plist")
			        spriteController:removeTexture("public/acdybjj.png")
				end
			elseif v.type=="gpsj" then
		    	if flag==1 then
		    		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		            spriteController:addPlist("public/acGpsj/acGpsj.plist")
					spriteController:addTexture("public/acGpsj/acGpsj.png")
					spriteController:addPlist("public/acdybjj.plist")
					spriteController:addTexture("public/acdybjj.png")
					spriteController:addPlist("public/newYearImages.plist")
					spriteController:addTexture("public/newYearImages.pvr.ccz")
					-- spriteController:addPlist("public/vipShop2Images.plist")
				    -- spriteController:addTexture("public/vipShop2Images.pvr.ccz")
			        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
				    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		        else
				    spriteController:removePlist("public/acGpsj/acGpsj.plist")
					spriteController:removeTexture("public/acGpsj/acGpsj.png")
					spriteController:removePlist("public/acdybjj.plist")
					spriteController:removeTexture("public/acdybjj.png")
					spriteController:removePlist("public/newYearImages.plist")
					spriteController:removeTexture("public/newYearImages.pvr.ccz")
					-- spriteController:removePlist("public/vipShop2Images.plist")
				    -- spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
		        end
		    end
	    end
    end
end

function dailyActivityVoApi:showWeChatPublicDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acWeChatPublicDialog"
	local td=acWeChatPublicDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("acWeChatPublic_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

function dailyActivityVoApi:clear()
	for index,vo in pairs(self.allActivity) do
		if(vo and vo.dispose)then
			vo:dispose()
			self.allActivity[index]=nil
		end
	end
	if receivereward1Vo then
		receivereward1Vo:dispose()
	end
	if receivereward2Vo then
		receivereward2Vo:dispose()
	end

	if receiverewardVo then
		receiverewardVo:dispose()
	end
	self.functionKeys=nil
	self.allActivity={}--不能为nil
	self.newAcNums = nil
end
