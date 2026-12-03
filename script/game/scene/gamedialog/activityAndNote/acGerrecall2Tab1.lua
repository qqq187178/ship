acGerrecall2Tab1 ={}
function acGerrecall2Tab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acGerrecall2Tab1:init(layerNum,parent,bkgW,bkgH)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bkgW=bkgW
    self.bkgH=bkgH

    self:initTitle()
    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acGerrecall2Tab1:initTableView()
    local vo=acGerrecallVoApi:getAcVo()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBkg
    if vo.appear and vo.appear == 2 then
        jpgBkg =CCSprite:create("public/acGerrecall_bkg2.jpg")
    else
        jpgBkg =CCSprite:create("public/acGerrecall_bkg.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBkg:setScaleX(576/jpgBkg:getContentSize().width)
    jpgBkg:setAnchorPoint(ccp(0.5,1))
    jpgBkg:setPosition(ccp(self.bkgW*0.5, self.bkgH-250))
    self.bgLayer:addChild(jpgBkg)

    local fsize=G_getLS(25,18)
    local lb1 = GetTTFLabel(getlocal("ac_movgazh1_tab1_lb1"),fsize)
    lb1:setAnchorPoint(ccp(0,0.5))
    lb1:setPosition(ccp(20,540))
    self.bgLayer:addChild(lb1)

    if vo.appear and vo.appear == 2 then
        local lb2 = GetBMLabel(vo.nld,G_GoldFontSrc)
        lb2:setAnchorPoint(ccp(0,0.5))
        lb2:setPosition(ccp(lb1:getPositionX()+lb1:getContentSize().width+2,lb1:getPositionY()))
        self.bgLayer:addChild(lb2)
        lb2:setScale(0.6)

        local lb3 = GetTTFLabel(getlocal("ac_movgazh1_tab1_lb2"),fsize)
        lb3:setAnchorPoint(ccp(0,0.5))
        lb3:setPosition(ccp(lb2:getPositionX()+lb2:getContentSize().width*0.6+2,lb2:getPositionY()))
        self.bgLayer:addChild(lb3)

        local tvY = 20
        local tvH = jpgBkg:getPositionY() - jpgBkg:getContentSize().height - tvY - 10

        local lineBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_box.png",CCRect(4, 5, 2, 2),function()end)
        lineBg:setContentSize(CCSizeMake(self.bkgW-10,tvH+14))
        lineBg:setPosition(ccp(self.bkgW*0.5,tvY))
        lineBg:setAnchorPoint(ccp(0.5,0))
        self.bgLayer:addChild(lineBg)

        local topLineSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
        topLineSp:setAnchorPoint(ccp(0.5,0))
        topLineSp:setPosition(ccp(self.bkgW*0.5,jpgBkg:getPositionY() - jpgBkg:getContentSize().height-5))
        self.bgLayer:addChild(topLineSp)
        topLineSp:setScaleX(576/topLineSp:getContentSize().width)

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,tvH),nil)--self.bkgH-265
        self.tv:setAnchorPoint(ccp(0,0))
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setPosition(ccp(0,tvY))
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)

        local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), function()end)
        topForbidSp:setContentSize(CCSizeMake(self.bkgW,self.bkgH-tvH-tvY-50))--50标题高度
        topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        topForbidSp:setAnchorPoint(ccp(0.5, 0))
        topForbidSp:setPosition(self.bkgW*0.5,tvH+tvY)
        topForbidSp:setVisible(false)
        self.bgLayer:addChild(topForbidSp)
    else
        local lb2 = GetTTFLabel(vo.nld,fsize+5)
        lb2:setColor(G_ColorYellow)
        lb2:setAnchorPoint(ccp(0,0.5))
        lb2:setPosition(ccp(lb1:getPositionX()+lb1:getContentSize().width+2,lb1:getPositionY()))
        self.bgLayer:addChild(lb2)

        local lb3 = GetTTFLabel(getlocal("ac_movgazh1_tab1_lb2"),fsize)
        lb3:setAnchorPoint(ccp(0,0.5))
        lb3:setPosition(ccp(lb2:getPositionX()+lb2:getContentSize().width+2,lb2:getPositionY()))
        self.bgLayer:addChild(lb3)

        local lb4 = GetTTFLabel(getlocal("ac_movgazh1_tab1_lb3"),G_getLS(28,22))
        lb4:setAnchorPoint(ccp(0.5,0.5))
        lb4:setPosition(ccp(self.bkgW*0.6,lb2:getPositionY()-30))
        self.bgLayer:addChild(lb4)

        local lb5 = GetTTFLabel(getlocal("ac_movgazh1_tab1_lb4"),G_getLS(30,25))
        lb5:setAnchorPoint(ccp(1,0.5))
        lb5:setPosition(ccp(self.bkgW-20,lb2:getPositionY()-60))
        self.bgLayer:addChild(lb5)

        local awTb=vo.gift[vo.r]
        local rdTb=FormatItem2(awTb)
        for k1,v1 in pairs(rdTb) do
            v1.num=v1.num*vo.ratio

            local iconSx=250+(k1%3)*110
            local iconSy=160+(math.ceil(k1/3)-1)*100
            local iconSp,iconScale1=G_getItemIcon(v1,80,true,self.layerNum)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(iconSx,iconSy)
            self.bgLayer:addChild(iconSp)

            local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(iconSp:getContentSize().width-5,0)
            numLb:setScale(1/iconScale1)
            iconSp:addChild(numLb)
        end


        local function btnClick(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
            end
            PlayEffect(audioCfg.mouseClick)

            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.gerrecall then
                    acGerrecallVoApi:updata(sData.data.gerrecall) 
                    FormatItem2(sData.data.gerrecall.reward,true,true)
                    self:updateUI()
                end
            end
            socketHelper:gerrecall_lsreward(callFun)
        end

        local btnItem1=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",btnClick,1,getlocal("ac_movgazh1_tab1_lb5"),25)
        btnItem1:setAnchorPoint(ccp(0.5,0))
        self.btnItem1=btnItem1
        local btn1=CCMenu:createWithItem(btnItem1);
        btn1:setTouchPriority(-(self.layerNum-1)*20-4);
        btn1:setPosition(ccp(self.bkgW*0.5,30))
        self.bgLayer:addChild(btn1)
    end
end

function acGerrecall2Tab1:initTitle()
    local addy=50
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(self.bkgW*0.5, self.bkgH-60-addy))
    self.bgLayer:addChild(timeTime,3)
    local vo = acGerrecallVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), self.bkgH - 85-addy)
      self.bgLayer:addChild(timeLb,3)
      -- timeLb:setColor(ccc3(243,209,92))
    end

    local desStr
    if vo.appear and vo.appear == 2 then
        desStr = getlocal("ac_movgazh2_tab1_desc_v3")
    else
        desStr = getlocal("ac_movgazh2_tab1_desc")
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(380,80),desStr,22,kCCTextAlignmentLeft)
    llb:setColor(ccc3(101,227,254))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setPosition(ccp((self.bkgW-380)*0.5+10, self.bkgH-195-addy))
    self.bgLayer:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr
        if vo.appear and vo.appear == 2 then
            tabStr={"\n",getlocal("ac_movgazh1_tab1_info_v3_2"),getlocal("ac_movgazh1_tab1_info_v3_1"),"\n"}
        else
            tabStr={"\n",getlocal("ac_movgazh1_tab1_info1"),"\n"}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 50, self.bkgH - 110-addy))
    self.bgLayer:addChild(menuDesc,1)
end


function acGerrecall2Tab1:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return acGerrecallVoApi:getRewardCfgSize()
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bkgW, 170)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemBkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function () end)
        itemBkg1:setAnchorPoint(ccp(0.5,0.5))
        cell:addChild(itemBkg1)

        local cellH = 170
        local lb=GetTTFLabelWrap(getlocal("ac_movgazh2_tab1_totalDays_v3",{idx+1}),G_getLS(24,20),CCSizeMake(self.bkgW-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0.5))
        lb:setPosition(ccp(20,cellH - lb:getContentSize().height*0.5-2))
        cell:addChild(lb)

        itemBkg1:setContentSize(CCSizeMake(self.bkgW-20,math.max(itemBkg1:getContentSize().height,lb:getContentSize().height+4)))
        itemBkg1:setPosition(self.bkgW*0.5,lb:getPositionY())


        local centerY = (cellH - itemBkg1:getContentSize().height) * 0.5 + 20

        local itemBkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_list_bkg2.png",CCRect(80, 36, 1, 1),function () end)
        itemBkg2:setContentSize(CCSizeMake(self.bkgW-20,37))
        itemBkg2:setAnchorPoint(ccp(0.5,0))
        itemBkg2:setPosition(self.bkgW*0.5,centerY-70)
        cell:addChild(itemBkg2)

        local rewardCfg = acGerrecallVoApi:getRewardCfgByIndex(idx+1)
        local rdTb=FormatItem(rewardCfg,true,true)
        local iconSx=60
        local function showPropInfo()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        local vo = acGerrecallVoApi:getAcVo()
        for k1,v1 in pairs(rdTb) do
            v1.num=v1.num*vo.ratio
            local iconSp,iconScale1=G_getItemIcon(v1,80,true,self.layerNum,showPropInfo)--,nil,nil,nil,nil,true,nil,nil,nil,true)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setAnchorPoint(ccp(0.5,0.5))
            iconSp:setPosition(iconSx,centerY)
            cell:addChild(iconSp)

            local numLb=GetTTFLabel("x"..FormatNumber(v1.num),G_t5)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(iconSx,centerY-50)
            -- numLb:setScale(1/iconScale1)
            cell:addChild(numLb)

            iconSx = iconSx + 90
        end

        local canReward,flag = acGerrecallVoApi:checkIfCanRewardByIndex(idx+1)
        local btnStr = getlocal("daily_scene_get")
        if canReward == false and flag and flag == -1 then
            btnStr = getlocal("activity_hadReward")
        end
        local function rewardHandler(tag,object)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
                end
                PlayEffect(audioCfg.mouseClick)
                -- print("~~~~~~~~~rewardHandler: ", tag)
                local function callFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.gerrecall then
                        acGerrecallVoApi:updata(sData.data.gerrecall) 
                        -- FormatItem2(sData.data.gerrecall.reward,true,true)
                        local award = FormatItem(sData.data.gerrecall.reward,true)
                        for k,v in pairs(award) do
                            if v.type=="h" and v.eType=="s" then
                               heroVoApi:addSoul(v.key,v.num)
                            else
                               G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                            end
                        end
                        G_showRewardTip(award,true)
                        self:updateUI()
                    end
                end
                socketHelper:gerrecall_lsrewardByIndex(tag,callFun)
            end
        end   
        local rewardBtn=GetButtonItem("aD_small_btn.png","aD_small_btn_down.png","aD_small_btn_down.png",rewardHandler,idx+1,btnStr,G_getLS(25,18))
        rewardBtn:setAnchorPoint(ccp(1,1))
        local rewardMenu=CCMenu:createWithItem(rewardBtn)
        rewardMenu:setPosition(ccp(self.bkgW - 20,centerY))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(rewardMenu)
        if canReward == true then 
            rewardBtn:setEnabled(true)
        else
            rewardBtn:setEnabled(false)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acGerrecall2Tab1:updateUI()
    local vo = acGerrecallVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if vo.appear and vo.appear == 2 then
                if self.tv then
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            else
                self.btnItem1:setEnabled(vo.lg==0)
            end
        end
    end
end

function acGerrecall2Tab1:dispose()
    -- if self.bgLayer then
    --     self.bgLayer:removeFromParentAndCleanup(true)
    --     self.bgLayer=nil
    -- end
end
