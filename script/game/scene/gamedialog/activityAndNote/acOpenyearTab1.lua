acOpenyearTab1 ={}
function acOpenyearTab1:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    return nc
end

function acOpenyearTab1:init()
	self.boxNodeArr = {}
	self.giftNodeArr = {}
	self.bgLayer=CCLayer:create()
	
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acKndj/ac_kndj_bkg.jpg", ccp(G_SW / 2,G_SH - 405), {anchorCcp=ccp(0.5,1)})
    local banner = G_addSp_noPlist(self.bgLayer, "public/acKndj/ac_kndj_banner.png", ccp(0,G_SH-403), {anchorCcp=ccp(0,0)})

	local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,18))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 170))
    self.bgLayer:addChild(timeTips)

    local acVo = acOpenyearVoApi:getAcVo()

    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.et)
    local messageLabel=GetTTFLabel(timeStr,G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2,G_getPy(timeTips)-20))
    self.bgLayer:addChild(messageLabel)
	
    local desLb=GetTTFLabelWrap(getlocal("activity_openyear_des1"),20,CCSize(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    desLb:setAnchorPoint(ccp(0.5,0.5))
    desLb:setPosition(G_SW / 2,G_SH - 223)
	desLb:setColor(ccc3(255,235,156))
    self.bgLayer:addChild(desLb)
	local ty = G_isIPad(50,150)
	local tips = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,ty),getlocal("ac_openyear2024_tips"),20,G_SW,{fColor = ccc3(227,139,105),anchorCcp = ccp(0.5,0.5), lbType = "center",lbTypeV = "center"})
	
	--记录
	local reFunc = function()
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		local function showLog()
		   acOpenyearVoApi:showLogRecord(self.layerNum+1)
		end
		acOpenyearVoApi:getLog(showLog)
	end
	local reBtn = G_addBtn(self.bgLayer,self.layerNum+1,ccp(G_SW - 15, G_SH - 255),nil,"ac_kndj_jl.png","ac_kndj_jl.png",reFunc,{anchorCcp = ccp(1,0.5)})
	
	self:initBoxList()
	self:initGiftList()
	
	return self.bgLayer
end

function acOpenyearTab1:initBoxList()
	-- 福气值
	local luckReward,needLuck,bagReward=acOpenyearVoApi:getLuckyAndBagReward()
	local acPoint=acOpenyearVoApi:getF()
	local size = SizeOfTable(needLuck)
	local totalNum = needLuck[size]
	local per=acPoint/totalNum*100
    local proSpr = AddProgramTimer(self.bgLayer,ccp(325,G_SH- 330),101,102,nil,"ac_yjqx_pro_f.png","ac_yjqx_pro.png",103)
    self.timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    self.timerSprite:setPercentage(per)
    local pW,pH = G_getW(proSpr),G_getH(proSpr)

	local mw = 80
	local info = acOpenyearVoApi:getPropCfg(1)
	local cost = FormatItem(info,nil,true)[1]
	local costIcon = G_addItem(self.bgLayer, self.layerNum + 1,ccp(52,G_SH- 326),mw, cost, {isHideInfoPanelNum = true,isHideHasNum = true,isNoBg = true,anchorCcp=ccp(0.5,0.5), touchNum=5})
	local acPointLb = G_addLb(costIcon,ccp(mw / 2 + 7,8),acPoint,G_getLS(22,20),{anchorCcp = ccp(0.5,0.5)})
	self.acPointLb = acPointLb
	for key, value in pairs(needLuck) do
		--宝箱
	   local function jumpFunc(idx)
		   if G_checkClickEnable()==false then
			   do return end
		   else
			   base.setWaitTime=G_getCurDeviceMillTime()
		   end
		   local flag=acOpenyearVoApi:getLuckState(key)
			if flag == 2 then
				local function refreshFunc(rewardlist)
					if key==4 then
						local desStr
						if key==4 then
							desStr="activity_openyear_chatMessage1"
						end
						local paramTab={}
						paramTab.functionStr="openyear2024"
						paramTab.addStr="i_also_want"
						local titleStr=getlocal("activity_openyear_fd_title" .. key)
						local message={key=desStr,param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_openyear2024_title"),value,titleStr}}
						chatVoApi:sendSystemMessage(message,paramTab)
					end

					-- 此处加弹板
					if rewardlist then
						local data = {
							dataTb = rewardlist,
							layerNum = self.layerNum
						}
						acOpenyearVoApi:showOyRewardDialog(data)
					end
					self:refresh()
				end
				local action="luckreward"
				local tid=key
				acOpenyearVoApi:socketOpenyear(action,refreshFunc,tid)
			else
				local ln = 4
				local size1 = SizeOfTable(FormatItem(luckReward[key],nil,true)) 
				local th = math.ceil(size1 / ln) * 130  + 150
				local ptb = {
					showProNum = true,
					okBtnStr = getlocal("confirm"),
					okFunc = function ()
						
					end
				}
				G_showReward5(self.layerNum+1, CCSizeMake(540, th), nil,luckReward[key],getlocal("ac_jjhd_award"), ln ,ptb)
			end
	   end
	   local rd = FormatItem(luckReward[key],nil,true)[1]
	   local x = pW * (key /  size) - 7
	  
	   local btn_tjlb,btn_tjlbMenu = G_addBtn(proSpr, self.layerNum+1, ccp(x,pH / 2), "", "ac_jszlg_box.png", "ac_jszlg_box.png", jumpFunc, {tag = key,anchorCcp=ccp(0.5, 0.5),childNum = 10})
	   btn_tjlb:setDisabledImage(nil)
	   btn_tjlb:setSelectedImage(nil)

	   local rLb = G_addLb(proSpr,ccp(x,-28),value,G_getLS(18,16),{anchorCcp = ccp(0.5,0.5)})
	   
	--    local function boxTouch(tag, obj)
			
	--    end

	--    local rItem,temp= G_addItem(proSpr,self.layerNum+1,ccp(x,pH / 2),80,rd,{callFun = boxTouch,touchNum = 4,isNoBg = true,childNum = 10,anchorCcp = ccp(0.5,0.5),tag = key})
	--    rItem:setOpacity(0)
	--    if tolua.cast(rItem:getChildByTag(66),"CCSprite") then
	-- 		tolua.cast(rItem:getChildByTag(66),"CCSprite"):setVisible(false)
	--    end
	 
	   --可领特效
	   local boxCanEffSp = G_addOneEff(proSpr, ccp(x,pH / 2 + 4), 9, "ac_jszlg_canRewardEff_", {delay = 0.1, childNum=2,isblend=false, startIdx=0, tag=100})
	   -- 晃一晃
	   local time = 0.11
	   local rotate1 = CCRotateTo:create(time, 15)
	   local rotate2 = CCRotateTo:create(time, -15)
	   local rotate3 = CCRotateTo:create(time, 10)
	   local rotate4 = CCRotateTo:create(time, -10)
	   local rotate5 = CCRotateTo:create(time, 0)
	   local delay = CCDelayTime:create(1)
	   local acArr = CCArray:create()
	   acArr:addObject(rotate1)
	   acArr:addObject(rotate2)
	   acArr:addObject(rotate3)
	   acArr:addObject(rotate4)
	   acArr:addObject(rotate5)
	   acArr:addObject(delay)
	   local seq = CCSequence:create(acArr)
	   local repeatForever = CCRepeatForever:create(seq)
	   boxCanEffSp:runAction(repeatForever)
	   boxCanEffSp:setVisible(false)
	   self.boxNodeArr[key] = {rItem = rItem,btn_tjlb =btn_tjlb,boxCanEffSp = boxCanEffSp,need = value}
   end
end

function acOpenyearTab1:refreshBoxList()
	local max = 0 
	local luckReward,needLuck,bagReward=acOpenyearVoApi:getLuckyAndBagReward()
	local acPoint=acOpenyearVoApi:getF()
	local size = SizeOfTable(needLuck)
	for key, value in pairs(self.boxNodeArr) do
		local flag=acOpenyearVoApi:getLuckState(key)
        value.boxCanEffSp:setVisible(flag == 2)
        local able = value.boxCanEffSp:isVisible()
        if able then
            value.btn_tjlb:setOpacity(0)
        else
            value.btn_tjlb:setOpacity(255)
        end
       
        if flag == 3  then
            value.btn_tjlb:setVisible(true)
            local spNormal = CCSprite:createWithSpriteFrameName("ac_jszlg_boxOpen.png")
            value.btn_tjlb:setNormalImage(spNormal)
        end
		if acPoint >= needLuck[key] then
            if max < key then
                max = key
            end
        end
    end
	local size = SizeOfTable(needLuck)
	local totalNum = needLuck[size]
	-- local per=acPoint/totalNum*100
    self.timerSprite:setPercentage(max / size * 100)
end

function acOpenyearTab1:initGiftList()
	local acVo = acOpenyearVoApi:getAcVo()
	local giftLayer=CCLayer:create()
	local luckReward,needLuck,bagReward=acOpenyearVoApi:getLuckyAndBagReward()
	local haveFdReward=acOpenyearVoApi:getP()
	self.bgLayer:addChild(giftLayer)
	local mH = 1136
	local giftCfg = {
		{pos = ccp(151,G_SH - (mH - 533)),image = "ac_kndj_gb_1.png",text = getlocal("ac_openyear2024_gift_name1")},
		{pos = ccp(471,G_SH - (mH - 466)),image = "ac_kndj_gb_2.png",text = getlocal("ac_openyear2024_gift_name2")},
		{pos = ccp(167,G_SH - (mH - 293)),image = "ac_kndj_gb_3.png",text = getlocal("ac_openyear2024_gift_name3")},
		{pos = ccp(472,G_SH - (mH - 252)),image = "ac_kndj_gb_4.png",text = getlocal("ac_openyear2024_gift_name4")},
	}

	--开启礼包
	local giftFun = function(t1,t2,key)
		self:clickAni(self.giftNodeArr[key].icon,function () self:clickFd(key) end)
	end

	--奖励预览
	local ckFun = function(t1,t2,key)
		local ln = 4
		local size = SizeOfTable(FormatItem(bagReward[key],nil,true)) 
		local th = math.ceil(size / ln) * 130  + 150
		local ptb = {
			showProNum = true,
			okBtnStr = getlocal("confirm"),
			okFunc = function ()
						
			end
		}
		G_showReward5(self.layerNum+1, CCSizeMake(540, th), getlocal("ac_openyear2024_rd_tips"),bagReward[key],getlocal("ac_jjhd_award"), ln ,ptb)
	end
	local showType = acVo.activeCfg.showType or {1,2,3,4}
	for key, value in pairs(giftCfg) do
		local node = G_addNode(giftLayer,value.pos)
		local fl = G_addSp(node,ccp(0,0),"ac_kndj_gift_fl.png",{anchorCcp = ccp(0.5,0.5)})
		local icon = G_addSp(node,ccp(15,87.5),value.image,{layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5),callFun = giftFun,tag = key})
		local imgstr = "ac_kndj_gb_" .. showType[key] .. ".png"
		local ck = G_addSp(node,ccp(131,3),"ac_kndj_ck.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5),callFun = ckFun,tag = key})
		local text = G_addWrapLb(node,ccp(0,5),value.text,20,G_getW(fl),{anchorCcp = ccp(0.5,0.5), lbType = "center",lbTypeV = "center"})
		local gemNode = G_addNode(node,ccp(100,42),{childNum = 8})
        local effect = G_addOneEff(node, ccp(-5,24), 10, "ac_kndj_fd_eff_", {delay = 0.1, childNum=3,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
		self.giftNodeArr[key] = {effect = effect,text = text,icon = icon,gemNode = gemNode}
	end
end

function acOpenyearTab1:refreshGiftList()
	local haveFdReward=acOpenyearVoApi:getP()
	for key, value in pairs(self.giftNodeArr) do
		local num = haveFdReward["p" .. key] or 0
		self:createGemNum(num,value.gemNode)
		value.effect:setVisible(num > 0)
    end
	local acPoint=acOpenyearVoApi:getF()
	self.acPointLb:setString(acPoint)
end

function acOpenyearTab1:createGemNum(txt,node)
	if node then
        node:removeAllChildrenWithCleanup(true)
    end
    local num = txt
    local spPic = "ac_kndj_number_"
    local sx = 0
    local len = string.len(num)
    local width = len  * 20
    node:setContentSize(CCSizeMake(width,60))
    local posXTb = G_getIconSequencePosx(1,23,width/2,len)
    for i=1,len do
        local scaleValue = 1
        local picStr=spPic..string.sub(num, i, i)..".png"
        local sp2=G_addSp(node, ccp(posXTb[i],20), picStr, {anchorCcp=ccp(0.5, 0.5), scale=scaleValue})
		if i == 1 then
			G_addSp(node, ccp(posXTb[1] - 24,20), "ac_kndj_number_x.png", {anchorCcp=ccp(0.5, 0.5), scale=scaleValue})
		end
	end
end

function acOpenyearTab1:refresh()
	self:refreshBoxList()
	self:refreshGiftList()
end

function acOpenyearTab1:clickFd(key)
	if G_checkClickEnable()==false then
		do
			return
		end
	else
		base.setWaitTime=G_getCurDeviceMillTime()
	end
	local haveNum = 0
	local haveFdReward=acOpenyearVoApi:getP()
	if SizeOfTable(haveFdReward) > 0 then
		haveNum=haveFdReward["p" ..key] or 0
	end
	
	if tonumber(haveNum)<=0 then
		G_showTipsDialog(getlocal("ac_openyear2024_tips2"))
		return
	end

	-- 开启礼包
	local function refreshFunc(rewardlist,fqNum)
		-- 此处加弹板
		if rewardlist then
			local data = {
				dataTb = rewardlist,
				layerNum = self.layerNum
			}
			acOpenyearVoApi:showFdRewardDialog(data)
			self:refresh()
		end
	end
	local action="openbag"
	local tid=key
	local count=1
	acOpenyearVoApi:socketOpenyear(action,refreshFunc,tid,count)
end

function acOpenyearTab1:clickAni(node,callBack)
	node:setScale(1)
	local ac1 = CCScaleTo:create(0.1,0.92)
	local ac2 = CCScaleTo:create(0.3,1.05)
	local ac3 =CCCallFuncN:create(callBack)
	local ac4 = CCScaleTo:create(0.2,1)
	local seq = G_getActionSequence({ac1,ac2,ac3,ac4})
	node:runAction(seq)	
end

function acOpenyearTab1:tick()
end

function acOpenyearTab1:dispose( )
    self.layerNum=nil
	G_rj("public/acKndj/ac_kndj_bkg.jpg")
	G_rj("public/acKndj/ac_kndj_banner.png")
end
