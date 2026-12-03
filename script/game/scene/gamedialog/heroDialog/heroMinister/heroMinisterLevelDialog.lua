heroMinisterLevelDialog=smallDialog:new()

function heroMinisterLevelDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function heroMinisterLevelDialog:init(layerNum, mid, callBack)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum
	self.callBack=callBack

	self.isTouch=true
    self.isUseAmi=true

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
	self.bgSize=CCSizeMake(600, G_getLS(630,660))
    self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.mid=mid

	local function closeFun()
		self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local titleStr=""
    local titleLb=GetTTFLabelWrap(getlocal(titleStr),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)
    self.titleLb=titleLb

	local function nilFunc()
	end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.bgSize.width - 4,self.bgSize.height-50-150))
    contentBg:setPosition(ccp(self.bgSize.width / 2, 150))
    self.bgLayer:addChild(contentBg)

    self.tvW=self.bgSize.width
    self.tvH=self.bgSize.height-50
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function heroMinisterLevelDialog:tvHandler(cell,idx,cellH)
    local vo=heroMinisterVoApi:getMinisterVoByMid(self.mid)
    if vo==nil then
        do return end
    end

	local midx=50
	local ssy=cellH-36
    local function clkCardFun(a,b,tag)
        heroMinisterVoApi:showSXInfo(self.layerNum+1, vo)
    end
	heroMinisterVoApi:getCard(cell, ccp(40, ssy), vo, self.layerNum, clkCardFun, 0)

    G_addSp(cell, ccp(self.tvW-50, self.tvH-80), "minister_infoBtn1.png", {anchorCcp=ccp(0.5, 0.5), scale=1.2, layerNum=self.layerNum+1, callFun=clkCardFun, childNum=10})
	
    ssy=ssy-180
    -- G_addBtn(cell, self.layerNum, ccp(midx,ssy), getlocal("heroMiniSter_lb30"), "minister_btn1.png", "minister_btn2.png", clkCardFun, {touchNum=5, anchorCcp=ccp(0,1)})
    -- ssy=ssy-60

    local sxTb = vo.sxTb
    local type=self:getType()
    local titleStr=type==1 and "heroMiniSter_lb9" or "heroMiniSter_lb10"
    self.titleLb:setString(getlocal(titleStr))
	if type==1 then
        local nextSxTb=vo.nextLvSxTb
		self:initSX(cell, vo, nextSxTb)
		self:initBtn_levelUP(cell, vo)

        local maxTFlv=ministerCfg.ministerMaxLv
        local tfLb=G_addWrapLb(cell, ccp(5, ssy), getlocal("heroMiniSter_lb31",{vo.lv}), G_getLS(20,18), 200, {anchorCcp=ccp(0,1), lbType="center"})
        -- local skillMaxLv=ministerCfg.skillMaxLv
        ssy=ssy-G_getH(tfLb)
        G_addWrapLb(cell, ccp(5, ssy), getlocal("heroMiniSter_lb32",{vo.lv}), G_getLS(20,18), 200, {anchorCcp=ccp(0,1), lbType="center"})
	elseif type==2 then
        local nextSxTb=vo.nextStarSxTb
		self:initSX(cell, vo, nextSxTb)
		self:initBtn_star(cell, vo)

        local maxlv=math.min(vo.lv+10, ministerCfg.ministerMaxLv)
        local tfLb=G_addWrapLb(cell, ccp(5, ssy), getlocal("heroMiniSter_lb33",{maxlv}), G_getLS(20,18), 200, {anchorCcp=ccp(0,1), lbType="center"})
	end
end

function heroMinisterLevelDialog:initSX(cell, vo, nextSxTb)
    local sxTb = vo.sxTb
    local sx=250
    local sy=self.tvH-10
    local bkgW=self.tvW-sx-20
    local bkgH=160
    G_addWrapLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb5"), G_getLS(20,18), bkgW, {anchorCcp=ccp(0,1), lbType="center"})
    sy=sy-32
    local sxBkg=G_addScale9Sp(cell, ccp(sx, sy), "minister_img1.png", CCRect(20,20,1,1), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,1)} )
    local index=1
    for k,v in pairs(sxTb) do
        self:getPro(sxBkg, index, k, v, vo.maxSxNum, bkgH)
        index=index+1
    end
    sy=sy-bkgH-20
    G_addWrapLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb6"), G_getLS(20,18), bkgW, {anchorCcp=ccp(0,1), lbType="center"})
    sy=sy-32
    local sxBkg2=G_addScale9Sp(cell, ccp(sx, sy), "minister_img1.png", CCRect(20,20,1,1), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,1)} )
    local index=1
    for k,v in pairs(nextSxTb) do
        local addNum=v-sxTb[k]
        self:getPro(sxBkg2, index, k, v, vo.maxSxNum, bkgH, addNum)
        index=index+1
    end

end

function heroMinisterLevelDialog:initBtn_levelUP(cell, vo)
	local curNum=heroMinisterVoApi:getBagNum("p1")
	local maxNum=ministerCfg.ministerLevelList[vo.lv+1].needExp
	local sx=self.bgSize.width*0.5

    G_addSp(cell, ccp(sx-20, 80), "minister_prop_p1.png", { anchorCcp=ccp(1,0.5), scale=0.35})
    self.numLb=G_addLb(cell, ccp(sx-12, 80), FormatNumber(curNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5)})
    local btnEnable=false
    if curNum>=maxNum then
    	btnEnable=true
    	self.numLb:setColor(G_ColorWhite)
    else
    	btnEnable=false
    	self.numLb:setColor(G_ColorRed)
    end

    local function clkFun(a,b,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- if btnEnable==false then
        -- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb34"),30)
        -- 	return
        -- end
        self:reqData()
    end
    local btn=G_addBtn(cell, self.layerNum+1, ccp(sx,10), getlocal("heroMiniSter_lb9"), "minister_btn1.png", "minister_btn2.png", clkFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    btn:setEnabled(btnEnable)

    local str=ministerCfg.ministerStarList[1].lvLimit
    G_addWrapLb(cell, ccp(20, 100), getlocal("heroMiniSter_lb4",{str}), G_getLS(20,16), self.bgSize.width-40, {anchorCcp=ccp(0,0), lbType="center", fColor=G_ColorGreen})
end

function heroMinisterLevelDialog:reqData(isStar)
    local function getDataback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            heroMinisterVoApi:updateData(sData)
            self:updateUI()

            if self.callBack then
                self.callBack()
            end

            local tipStr=getlocal("heroMiniSter_lb50")
            local type=self:getType()
            if isStar==true then
                tipStr=getlocal("heroMiniSter_lb51")
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,nil)
        end
    end
    socketHelper:minister_upgrade(self.mid, getDataback)
end

function heroMinisterLevelDialog:getType()
    local vo=heroMinisterVoApi:getMinisterVoByMid(self.mid)
    
    if heroMinisterVoApi:canLevelStar(vo)==true then
        return 2
    elseif heroMinisterVoApi:canLevelUp(vo)==true then
        return 1
    end
    return 0
end

function heroMinisterLevelDialog:initBtn_star(cell, vo)
	local curNum=heroMinisterVoApi:getBagNum(vo.fid)
	local maxNum=ministerCfg.ministerStarList[vo.starNum+1].needFNums
	local sx=self.bgSize.width*0.5
    local quality=ministerCfg.mFragmentList[vo.fid].quality
    local spId="p"..(quality+1)
    local wnNum=heroMinisterVoApi:getBagNum(spId) --万能碎片
	
    local rd={}
    rd.minister={}
    rd.minister[1]={}
    rd.minister[1][vo.fid]=1
    local item=FormatItem(rd, true, true)[1]
    G_addItem(cell, self.layerNum+1, ccp(sx-22, 80), 35, item, {anchorCcp=ccp(1,0.5), touchNum=5, isHideInfoPanelNum=true})
    -- G_addSp(cell, ccp(sx-22, 80), "minister_sp_small.png", { anchorCcp=ccp(1,0.5)})
    self.numLb=G_addLb(cell, ccp(sx-20, 80), FormatNumber(curNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5)})
    local btnEnable=true
    if curNum>=maxNum then
    	btnEnable=true
    	self.numLb:setColor(G_ColorWhite)
    else
    	btnEnable=false
    	self.numLb:setColor(G_ColorRed)
    end

    local function clkFun()
        if btnEnable==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb34"),30)
        	return
        end

        self:reqData(true)
    end
    local btn=G_addBtn(cell, self.layerNum+1, ccp(sx,10), getlocal("heroMiniSter_lb10"), "minister_btn1.png", "minister_btn2.png", clkFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    btn:setEnabled(btnEnable)

    local function showDHFun( ... )
    	if wnNum<1 then
    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb36"),30)
        	return
    	end
    	local function callBack(dhNum)
    		-- 如果直接升星
    		if dhNum==-1 then
    			self:reqData(true)
    		else
	      --       local curNum=heroMinisterVoApi:getBagNum(vo.fid)
	      --       if curNum>=maxNum then
			    -- 	btnEnable=true
			    -- 	self.numLb:setColor(G_ColorWhite)
			    -- else
			    -- 	btnEnable=false
			    -- 	self.numLb:setColor(G_ColorRed)
			    -- end
                self:updateUI()
			end
        end
        heroMinisterVoApi:showDHDialog(self.layerNum+1, vo, callBack)
    end

    if curNum<maxNum and quality>1 then
        local bkgPic=ministerCfg.propList[spId].iconbg
        -- G_addSp(cell, ccp(sx+76,36), bkgPic, {anchorCcp=ccp(0,0.5), scale=0.35})
        G_addSp(cell, ccp(sx+120,18), "minister_sp_small2.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum+1, callFun=showDHFun, scale=0.8})
        G_addLb(cell, ccp(sx+120,36), getlocal("heroMiniSter_lb8"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
    end
    
    local str=ministerCfg.ministerStarList[1].lvLimit
    G_addWrapLb(cell, ccp(20, 120), getlocal("heroMiniSter_lb4",{str}), G_getLS(20,18), self.bgSize.width-40, {anchorCcp=ccp(0,0), lbType="center", fColor=G_ColorGreen})
end

function heroMinisterLevelDialog:getPro(cell, idx, pName, baseNum, maxNum, sy, addNum)
    local sx=20
    local bkgH=45
    local bkg=G_addScale9Sp(cell, ccp(sx, sy-bkgH*idx-10), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW-sx-10,bkgH), {anchorCcp=ccp(0,0), opacity=0} )
    
    local nameStr=getlocal("heroMiniSter_property_"..pName).." "..baseNum
    local nameLb=G_addLb(bkg, ccp(sx, 30), nameStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    if addNum then
        G_addLb(bkg, ccp(sx+200, 30), "+"..addNum, 22, {anchorCcp=ccp(0,1), fColor=G_ColorEquipGreen})
    end

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("minister_pro"..idx..".png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(baseNum/maxNum*100);
    loadingProgress:setPosition(sx, 10);
    bkg:addChild(loadingProgress,5)

    local loadingBg = CCSprite:createWithSpriteFrameName("minister_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(sx, 10);
    bkg:addChild(loadingBg,3);
end

function heroMinisterLevelDialog:updateUI(noReset)
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterLevelDialog:dispose()
end