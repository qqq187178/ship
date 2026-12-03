-- 夺海奇兵 相生相克关系小面板
killRaceMarryKeZhiSmallDialog=smallDialog:new()

function killRaceMarryKeZhiSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function killRaceMarryKeZhiSmallDialog:init(layerNum)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	self.bgSize=CCSizeMake(560,G_VisibleSizeHeight-200)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(self.bgLayer:getPositionX(),self.bgLayer:getPositionY()+30))
    self.dialogLayer:addChild(self.bgLayer,2)

    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(220)
    self.dialogLayer:addChild(touchDialogBg,1)

    -- 克制图解
    local kezhiSp = CCSprite:createWithSpriteFrameName("killRace_marry_kezhi.png")
    kezhiSp:setAnchorPoint(ccp(0.5,1))
    kezhiSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-60))
    self.bgLayer:addChild(kezhiSp)

    local fontSize = 25
    if G_getCurChoseLanguage~="cn" and G_getCurChoseLanguage~="tw" then
		fontSize = 22
	end

    -- 标题
    local titleLb = GetTTFLabelWrap(getlocal("killRace_ke_zhi_title"),G_t4,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-25))
    self.bgLayer:addChild(titleLb)

    -- 航母
    local shipNameLb = GetTTFLabelWrap(getlocal("huojianche"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    shipNameLb:setAnchorPoint(ccp(0.5,1))
    shipNameLb:setPosition(ccp(57,104))
    kezhiSp:addChild(shipNameLb)
    -- 护卫舰
    shipNameLb = GetTTFLabelWrap(getlocal("zixinghuopao"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    shipNameLb:setAnchorPoint(ccp(0.5,1))
    shipNameLb:setPosition(ccp(185,198))
    kezhiSp:addChild(shipNameLb)
    -- 战列舰
    shipNameLb = GetTTFLabelWrap(getlocal("tanke"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    shipNameLb:setAnchorPoint(ccp(0.5,1))
    shipNameLb:setPosition(ccp(181,12))
    kezhiSp:addChild(shipNameLb)
    -- 潜艇
    shipNameLb = GetTTFLabelWrap(getlocal("jianjiche"),G_t4,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    shipNameLb:setAnchorPoint(ccp(0.5,1))
    shipNameLb:setPosition(ccp(310,104))
    kezhiSp:addChild(shipNameLb)

    -- 提示
    local promptLb = GetTTFLabelWrap(getlocal("killRace_marry_kezhi_desc"),G_t5,CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    promptLb:setAnchorPoint(ccp(0.5,1))
    promptLb:setPosition(ccp(self.bgSize.width/2,kezhiSp:getPositionY()-kezhiSp:getContentSize().height-28))
    promptLb:setColor(G_ColorServerLocalBlue)
    self.bgLayer:addChild(promptLb)

    -- 分割线
    local lineSp = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
    lineSp:setAnchorPoint(ccp(0.5,1))
    lineSp:setPosition(ccp(self.bgSize.width/2,promptLb:getPositionY()-promptLb:getContentSize().height-5))
    self.bgLayer:addChild(lineSp)

    self:initTableView1()

    local requestBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_near_bottom_bg.png",CCRect(53,30,1,1),function()end)
    requestBtnBg:setContentSize(CCSizeMake(217,60))
    requestBtnBg:setAnchorPoint(ccp(0.5,1))
    requestBtnBg:setPosition(ccp(self.bgSize.width/2,7))
    self.bgLayer:addChild(requestBtnBg)

    --确定
    local function confirmHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local sureItem=GetButtonItem("newUI_near_change_btn.png","newUI_near_change_btn_down.png","newUI_near_change_btn_down.png",confirmHandler,1,getlocal("ok"),25,11)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(requestBtnBg:getContentSize().width/2,requestBtnBg:getContentSize().height/2+4))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6)
    requestBtnBg:addChild(sureMenu)

	self:show()
	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceMarryKeZhiSmallDialog:initTableView1()
		
	local content1 = {}
	local content2 = {}

	table.insert(content1,getlocal("killRace_marrr_weather_effect"))
    for k,v in pairs(killRaceCfg.weather) do
        local str = killRaceVoApi:getWeatherStr(v.id)
        table.insert(content1,str)
    end
	table.insert(content2,getlocal("killRace_marrr_ocean_effect"))
	table.insert(content2,getlocal("killRace_marrr_ocean_effect_1"))
	table.insert(content2,getlocal("killRace_marrr_ocean_effect_2"))
	table.insert(content2,getlocal("killRace_marrr_ocean_effect_3"))
	table.insert(content2,getlocal("killRace_marrr_ocean_effect_4"))
	table.insert(content2,getlocal("killRace_marrr_ocean_effect_5"))
    table.insert(content2,getlocal("killRace_marrr_ocean_effect_6"))
    table.insert(content2,getlocal("killRace_marrr_ocean_effect_7"))
    table.insert(content2,getlocal("killRace_marrr_ocean_effect_8"))

	local fontSize = 26
	local fontDiffY = 5 -- 文件上下间隔
	if G_isLongLanguage()==true then
		fontSize = 20
	end
	local cellWidth = self.bgSize.width-60
    local fontWidth = cellWidth-60
	-- 先计算文字高度
	local function getCellHeight()
		
		local retHeight = fontDiffY + 20 -- 10为风格线预留
		local label
        local labelHei
		for k,v in pairs(content1) do
            if k==1 then
    			local label = GetTTFLabelWrap(v,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    			retHeight = retHeight + label:getContentSize().height + fontDiffY
		    else
                local label,labelHei=G_getRichTextLabel(v,nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                retHeight = retHeight + labelHei + fontDiffY
            end
        end
		for k,v in pairs(content2) do
            if k==1 then
    			local label = GetTTFLabelWrap(v,G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    			retHeight = retHeight + label:getContentSize().height + fontDiffY
		    else
                local label,labelHei=G_getRichTextLabel(v,nil,fontSize,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                retHeight = retHeight + labelHei + fontDiffY
            end
        end
		return retHeight
	end
	local cellHeight = getCellHeight()

	local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local lbPosY = cellHeight-5
            for k,v in pairs(content1) do
                local label
                local labelHeight = 0
                if k==1 then
    				label = GetTTFLabelWrap(v,G_t4,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
				    labelHeight = label:getContentSize().height
                else
                    label,labelHeight=G_getRichTextLabel(v,nil,G_t5,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                end
                label:setAnchorPoint(ccp(0.5,1))
				label:setPosition(ccp(cellWidth/2,lbPosY))
				cell:addChild(label)
				if k~=1 then
				else
					-- label:setColor(G_ColorYellowPro)
				end
				lbPosY = lbPosY - labelHeight - 5
			end 

			lbPosY = lbPosY - 10
			-- 分割线
		    local lineSp = CCSprite:createWithSpriteFrameName("killRace_blue_line.png")
		    lineSp:setAnchorPoint(ccp(0.5,0.5))
		    lineSp:setPosition(ccp(cellWidth/2,lbPosY))
		    cell:addChild(lineSp)

		    lbPosY = lbPosY - 15

			for k,v in pairs(content2) do
				local label
                local labelHeight = 0
                if k==1 then
                    label = GetTTFLabelWrap(v,G_t4,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    labelHeight = label:getContentSize().height
                else
                    label,labelHeight=G_getRichTextLabel(v,nil,G_t5,fontWidth,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
                end
				label:setAnchorPoint(ccp(0.5,1))
				label:setPosition(ccp(cellWidth/2,lbPosY))
				cell:addChild(label)
				if k~=1 then
				else
					-- label:setColor(G_ColorYellowPro)
				end
				lbPosY = lbPosY - labelHeight - 5
			end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local tvHeightDiff = 0
    if G_getCurChoseLanguage()=="ru" then
        tvHeightDiff = -40
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgSize.height-145-314-20+tvHeightDiff-30),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tableView:setAnchorPoint(ccp(0,0))
    tableView:setPosition(ccp(30,25))
    tableView:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tableView,2)

end







