-- 装扮宝库 宝库总览弹板
acFtyxRecordSD=newSmallDialog:new()

function acFtyxRecordSD:new(tabIndex, poolData)
	local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
    }
    setmetatable(nc, self)
    self.reportData = {}
    self.dialogHeight = 720
    self.dialogWidth = 540

	self.__index=self
    self.ranStrArr = {getlocal("ac_bbw_rank2"),getlocal("ac_bbw_rank3"),getlocal("ac_bbw_rank4"),getlocal("ac_ftyx_lottery_record_reward_num4"),getlocal("ac_ftyx_lottery_record_reward_num5")}
	return nc
end

function acFtyxRecordSD:initOtherParams(params)
    self.type = params.type
end

function acFtyxRecordSD:initContent()
	local tabArr = {getlocal("ac_ftyx_lottery_record_tab1"), getlocal("ac_ftyx_lottery_record_tab2")}
	-- 页签按钮

    self.VoApi = acFtyxVoApi
    if self.type and self.type == "jjry" then
        self.VoApi = acJjryVoApi
    end

    self.vo = self.VoApi:getAcVo()
	self:initTabBtn(tabArr)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 50, 15}, 8}
end

function acFtyxRecordSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1= 262
    local midW1= 6
    local sx = btnW1 / 2 + 5
	local tabPosY = self.dialogHeight - 75
	for k,v in pairs(tabArr) do
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(k)
        tabBtnItem:addChild(lb)
	end
	tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)

	self.layerWidth = self.dialogWidth
	self.layerHeight = self.dialogHeight - 105

	self:initLayerTb()

	if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    local rect=CCSizeMake(self.dialogWidth - 6,30)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(self.dialogWidth / 2,30))
    self.bgLayer:addChild(touchDialogBg,20)
    local str = getlocal("ac_ftyx_lottery_record_tips")
    local tips = G_addWrapLb(touchDialogBg,ccp(self.dialogWidth / 2,15),str,G_getLS(20,16),self.dialogWidth - 6,{anchorCcp=ccp(0.5, 0.5),lbType="center",fColor = ccc3(244,135,57)})
end

function acFtyxRecordSD:tabClick(idx, isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
	self:getDataByIdx(idx)
end

function acFtyxRecordSD:getDataByIdx(tabType)
    if tabType == nil then
        tabType = 1
    end
    local function reqCallFunc(data)
        if data then
            self.reportData = data
        else
            self.reportData = {
                {
                    [1] = 1,            -- //zid
                    [2] =261031686,     --//uid
                    [3] ="雷欧富宾迦勒",  --//nickname
                    [4] =1,            --//luckyList中下标
                    [5] = 100,         --//钻石数
                    [6] ="a52",         --//时间
               
                },
                {
                    [1] = 1,            -- //zid
                    [2] =261031686,     --//uid
                    [3] ="雷欧富宾迦勒",  --//nickname
                    [4] =10,            --//luckyList中下标
                    [5] = 100,         --//钻石数
                    [6] ="a52",         --//时间
                }
            }
        end
        self:switchTab(tabType)
    end
    if tabType == 1 then 
        self.VoApi:getLotteryReport(reqCallFunc)
    elseif tabType == 2 then
        self.VoApi:getLucyReport(reqCallFunc)
    end
	-- reqCallFunc()
end

function acFtyxRecordSD:initLayerTb()
	if self.layerTb==nil then
		self.layerTb = {}
		local layerCount = 2

	    for kk=1,layerCount do
	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogWidth))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
            
	        layer:setVisible(false)
	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end
            if kk == 1 then 
				self:initTab1Layer()
            elseif kk == 2 then 
				self:initTab2Layer()
			end
	    end
	end
end

function acFtyxRecordSD:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    for i=1,self.allTabNum do
        if(i==tabType)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, 0))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999333,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
    if tabType == 1 and self.tv1 and tolua.cast(self.tv1, "LuaCCTableView") then
		self.tv1:reloadData()
    end

    if tabType == 2 and self.tv2 and tolua.cast(self.tv2, "LuaCCTableView") then
        self.tv2:reloadData()
    end
end

function acFtyxRecordSD:initTab1Layer()
    local function callBack1(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if(next(self.reportData)==nil)then
                return 0
            end
            return SizeOfTable(self.reportData)
        elseif fn=="tableCellSizeForIndex" then
            local cellData = self.reportData[idx + 1]
            local size = SizeOfTable(cellData[3])
            if size == 1 then
                return CCSizeMake(self.dialogWidth, 140)
            elseif  size == 10 then
                return CCSizeMake(self.dialogWidth, 385)
            end
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick()
                -- body
            end
            local cellData = self.reportData[idx + 1][3]
            local size = SizeOfTable(cellData)
            local width = 524
            if cellData then
                local height,titlePic,titleStr
                if size == 10 then
                    height = 380 
                    titleStr = getlocal("ac_ftyx_lottery_record_num10")
                    titlePic =  "ac_ftyx_tf_1.png"
                else
                    height = 135
                    titleStr = getlocal("ac_ftyx_lottery_record_num1")
                    titlePic =  "ac_ftyx_tf_2.png"
                end
                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
                bkg:setAnchorPoint(ccp(0.5, 0.5))
                bkg:setPosition(ccp(self.dialogWidth / 2, height / 2))
                bkg:setContentSize(CCSize(width, height))
                local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
                local floor = G_addSp(bkg,ccp(0,bH),titlePic,{anchorCcp = ccp(0,1)})
                local title = G_addLb(floor, ccp(5,G_getH(floor) / 2),titleStr,G_getLS(20,16),{anchorCcp=ccp(0, 0.5)})
                local time = G_addLb(floor, ccp(bW,G_getH(floor) / 2),G_getDataTimeStr(self.reportData[idx + 1][1]),22,{anchorCcp=ccp(1, 0.5)})
                
                if size == 10 then
                    local mid = 25
                    local offsetx = 55
                    local offsety = 85
                    for i = 1,size do
                        local tempData = cellData[i]
                        local data = self.VoApi:splitItemReward(tempData)
                        local rd = FormatItem(data, nil, true)
                        local icon,iconScale = G_getItemIcon(rd[1],80,true,self.layerNum + 10)
                        icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                        local j = i 
                        if i > 5 then
                            offsety = 255
                            j = i - 5
                        end
                        icon:setPosition((j-1) * (80 + mid) + offsetx,bH - offsety)
                        bkg:addChild(icon)

                        local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
                        numLb:setAnchorPoint(ccp(1,0))
                        numLb:setTag(88)
                        numLb:setPosition(icon:getContentSize().width-5,5)
                        icon:addChild(numLb)


                        local lucyIndex = 1
                        local luckyWidth = 90 * 0.4
                        local postb = {
                            [1] = ccp(G_getPx(icon),G_getPy(icon) - 40 - luckyWidth / 2 - 10),
                            [2] = ccp(G_getPx(icon) - luckyWidth  /  2 - 5,G_getPy(icon) - 40 - luckyWidth - 15),
                            [3] = ccp(G_getPx(icon) + luckyWidth / 2 + 5 ,G_getPy(icon) - 40 - luckyWidth - 15),
                        }
                        local luckyData
                        if self.type and self.type == "jjry" then
                            luckyData = self.VoApi:splitLuckyData(tempData.jjry)
                        else
                            luckyData = self.VoApi:splitLuckyData(tempData.ftyx)
                        end
                        for key, value in pairs(luckyData) do
                            if lucyIndex > 3 then
                                break
                            end
                            local str = "ac_ftyx_" .. value ..".png"
                            if self.type and self.type == "jjry" then
                                str = "ac_jjry_" .. value ..".png"
                            end
                            local sp = G_addSp(bkg,postb[lucyIndex],str,{anchorCcp = ccp(0.5,0.5),scale = 0.4})
                            lucyIndex = lucyIndex + 1
                        end
                        lucyIndex = 1
                    end
                else
                    for i = 1,size do
                        local tempData = cellData[i]
                        local data = self.VoApi:splitItemReward(tempData)
                        local rd = FormatItem(data, nil, true)
                        local icon,iconScale = G_getItemIcon(rd[1],80,true,self.layerNum+ 10)
                        icon:setTouchPriority((- (self.layerNum - 1) * 20 - 7))
                        icon:setPosition(210,bH - 80)
                        bkg:addChild(icon)

                        local numLb=GetTTFLabel("x"..FormatNumber(rd[1].num),22/iconScale)
                        numLb:setAnchorPoint(ccp(1,0))
                        numLb:setTag(88)
                        numLb:setPosition(icon:getContentSize().width-5,5)
                        icon:addChild(numLb)

                        local lucyIndex = 1
                        local luckyWidth = 90 * 0.4 / 2
                        local postb = {
                            [1] = ccp(G_getPx(icon) + 90,G_getPy(icon) + 20),
                            [2] = ccp(G_getPx(icon) + 90 - luckyWidth - 5 ,G_getPy(icon) - 18),
                            [3] = ccp(G_getPx(icon) + 90 + luckyWidth + 5,G_getPy(icon)- 18),
                        }
                        local luckyData
                        if self.type and self.type == "jjry" then
                            luckyData = self.VoApi:splitLuckyData(tempData.jjry)
                        else
                            luckyData = self.VoApi:splitLuckyData(tempData.ftyx)
                        end
                        for key, value in pairs(luckyData) do
                            if lucyIndex > 3 then
                                break
                            end
                            local str = "ac_ftyx_" .. value ..".png"
                            if self.type and self.type == "jjry" then
                                str = "ac_jjry_" .. value ..".png"
                            end
                            local sp = G_addSp(bkg,postb[lucyIndex],str,{anchorCcp = ccp(0.5,0.5),scale = 0.4})
                            lucyIndex = lucyIndex + 1
                        end
                        lucyIndex = 1
                    end
                end
                cell:addChild(bkg)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
    
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local tvH = self.dialogHeight - 105
    local hd= LuaEventHandler:createHandler(callBack1)
    self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setPosition(ccp(0,15))
    self.layerTb[1]:addChild(self.tv1)
end

function acFtyxRecordSD:initTab2Layer()
    local function callBack2(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if(next(self.reportData)==nil)then
                return 0
            end
            return SizeOfTable(self.reportData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth, 115)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick()
                -- body
            end
            local cellData = self.reportData[idx + 1]
            local width = 524
            if cellData then
                local titlePic
                local rank =  self.vo.acCfg.luckyList[cellData[4]].showRank
                if rank < 3 then
                    titlePic =  "ac_ftyx_tf_1.png"
                else
                    titlePic =  "ac_ftyx_tf_2.png"
                end
                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
                bkg:setAnchorPoint(ccp(0.5, 0.5))
                bkg:setPosition(ccp(self.dialogWidth / 2, 115 / 2))
                bkg:setContentSize(CCSize(width, 110))
                local bW,bH,bX,By = G_getW(bkg),G_getH(bkg),G_getPx(bkg),G_getPy(bkg)
                local floor = G_addSp(bkg,ccp(0,bH),titlePic,{anchorCcp = ccp(0,1)})
                local rankst = self.ranStrArr[rank]
                local title = G_addLb(floor, ccp(10,G_getH(floor) / 2),rankst,G_getLS(20, 16),{anchorCcp=ccp(0, 0.5)})
                local time = G_addLb(floor, ccp(bW - 3,G_getH(floor) / 2),G_getDataTimeStr(cellData[6]),G_getLS(20, 16),{anchorCcp=ccp(1, 0.5)})
                local  str = GetServerNameByID(cellData[1])
                local severName = G_addWrapLb(bkg, ccp(10,G_getH(bkg) - 50),str, G_getLS(20, 16), 200, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})
                
                local nameLb = G_addWrapLb(bkg, ccp(G_getW(bkg) / 2 -50, G_getH(bkg) - 55), cellData[3], G_getLS(20, 16), 200, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2})
                
                local diamond = G_addLb(bkg, ccp(10,G_getH(bkg) - 80),getlocal("ac_ftyx_lottery_record_gem_num",{cellData[5]}) ,G_getLS(20, 16),{anchorCcp=ccp(0, 0.5)})
                
                cell:addChild(bkg)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
    
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local tvH = self.dialogHeight - 105
    local hd= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH - 15),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setPosition(ccp(0,15))
    self.layerTb[2]:addChild(self.tv2)
end

function acFtyxRecordSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
