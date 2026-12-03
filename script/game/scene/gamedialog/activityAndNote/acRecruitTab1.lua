acRecruitTab1=commonDialog:new()

function acRecruitTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acRecruitTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acRecruitTab1:initTableView()
    local vo = acRecruitVoApi:getAcVo()
    local bkgW=640
    local bkgH=195
    
    local backSprite = G_addSp_noPlist(self.bgLayer, acRecruitVoApi:getBkgPic(), ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160), {anchorCcp=ccp(0.5,1)})
    -- G_addAcTime(backSprite, vo.st, vo.et, ccp(bkgW*0.5,bkgH-2), {anchorCcp=ccp(0.5,1), type=1})
    -- G_addInfoBtn(backSprite, self.layerNum, ccp(bkgW - 45, bkgH - 30), 3, "recruit_tab3", {paramTb={{},{},{}}})
    -- G_addLabelView(backSprite, self.layerNum, ccp(160,60), CCSizeMake(390, 120), getlocal("ac_pfzm_desc"), {fontsize=18})
    self.bkg=backSprite

    local cfg=vo.acCfg
    self.tvLen=#cfg.taskList1
    self.tvH=160
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-400-120), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 160)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local function clkFun1()
        acRecruitPanel1:showDialog(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth*0.2,20), "", "ac_recruit_btn1.png", "ac_recruit_btn2.png", clkFun1, {anchorCcp=ccp(0.5,0)})
    G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.2, 22), getlocal("ac_recruit_btn1"), G_getLS(22,18), {anchorCcp=ccp(0.5,0), fColor=ccc3(243,209,92)})

    local function clkFun2()
        acRecruitPanel2:showDialog(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth*0.5,20), "", "ac_recruit_btn3.png", "ac_recruit_btn4.png", clkFun2, {anchorCcp=ccp(0.5,0)})
    G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, 22), getlocal("ac_recruit_btn2"), G_getLS(22,18), {anchorCcp=ccp(0.5,0), fColor=ccc3(243,209,92)})

    local function shareFun()
        G_shareUrl_ger()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth*0.8,20), "", "ac_recruit_btn5.png", "ac_recruit_btn6.png", shareFun, {anchorCcp=ccp(0.5,0)})
    G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.8, 22), getlocal("ac_recruit_btn3"), G_getLS(22,18), {anchorCcp=ccp(0.5,0), fColor=ccc3(243,209,92)})

    self:updateUI()
end
function acRecruitTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acRecruitTab1:initCell(cell,idx)
    local vo=acRecruitVoApi:getAcVo()
    local cfg=vo.acCfg.taskList1[idx+1]
    local info=vo.task1[idx+1] or {0,0}
    local isOk=info[1]-info[2]*cfg.num[1]>=cfg.num[1]
    local isDraw=info[2]>=cfg.limit
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_recruit_item_bkg.png", CCRect(13, 50, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH-5))
    backSprie:setPosition(20, self.tvH-5)
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    cell:addChild(backSprie, 1)
    -- backSprie:setOpacity(0)
    
    -- local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("acXyjl_list_bg.png", CCRect(2, 2, 34, 34), function () end)
    -- itemBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH - 5))
    -- itemBg:setPosition(0, 0)
    -- itemBg:setAnchorPoint(ccp(0, 0))
    -- backSprie:addChild(itemBg)
    
    local titleBg = CCSprite:createWithSpriteFrameName("acDjjy_list_title1.png")
    titleBg:setPosition(0, self.tvH - 10)
    titleBg:setAnchorPoint(ccp(0, 1))
    backSprie:addChild(titleBg)
    
    local strDesc=acRecruitVoApi:getTaskName(cfg.type, cfg.num)..getlocal("ac_allianceshare_lab11",{info[2], cfg.limit})
    local descLb = GetTTFLabelWrap(strDesc, G_getLS(22,18), CCSizeMake(500, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    descLb:setPosition(20, backSprie:getContentSize().height-22)
    descLb:setAnchorPoint(ccp(0, 0.5))
    backSprie:addChild(descLb)
    -- descLb:setColor(ccc3(101, 227, 254))
    
    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    local awardTb = FormatItem(cfg.r, true, true)
    for j = 1, #awardTb do
        local icon, iconScale = G_getItemIcon(awardTb[j], 65, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(15 + (j - 1) * 70, 50))
        backSprie:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(awardTb[j].num), 18 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 0)
        icon:addChild(numLabel, 1)
    end
    
    local btnStr, btnType
    btnType = 1 --1前往 2可领取 3已领取
    btnStr = getlocal("ac_recruit_lb1")
    if isOk==true and isDraw==false then -- 可领取且未领取
        btnStr = getlocal("daily_scene_get")
        btnType = 2
    elseif isDraw==true then --已领取
        btnStr = getlocal("activity_hadReward")
        btnType = 3
    end
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(btnType == 1)then
            G_shareUrl_ger()
        elseif(btnType == 2)then
            local function getRewardCallback(fn, serverdata)
                local ret, sData = base:checkServerData(serverdata)
                if ret == true then
                    local acVo = dailyActivityVoApi:getActivityVo("recruit")
                    acVo:updateSpecialData(sData.data.recruit)

                    FormatItem2(sData.data.recruit.r, true, true)

                    self:updateUI()
                end
            end
            socketHelper:recruit_oldreward(cfg.type, cfg.index, getRewardCallback)
        end
    end
    local btnItem = GetButtonItem("acFqdzz_v2_btn1.png", "acFqdzz_v2_btn2.png", "acFqdzz_v2_btn2.png", listBtnCallback, nil, " ", G_getLS(22,18))
    btnItem:setScaleX(140 / btnItem:getContentSize().width)
    btnItem:setScaleY(63 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(510, 45))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, 25)
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(510, 45)
    backSprie:addChild(btnLabel, 1)
    
    if(btnType == 1)then -- 前往
        btnItem:setEnabled(true)
    elseif(btnType == 2)then -- 可领取
        btnItem:setEnabled(true)
    elseif(btnType == 3)then -- 已领取
        btnItem:setEnabled(false)
    end
end

function acRecruitTab1:updateUI()
    local vo = acRecruitVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    
end

function acRecruitTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
