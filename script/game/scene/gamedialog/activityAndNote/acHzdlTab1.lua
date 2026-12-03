acHzdlTab1 = commonDialog:new()

function acHzdlTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.posTb={ {174, 540}, {94, 449}, {94, 339}, {174, 231}, {320, G_is5x(220,235)}, {465, 231}, {545, 339}, {545, 449}, {465, 540}, {320, 525} }
    self.isSelted=false
    self.addH=-160
    self.curIdx=1
    return nc
end

function acHzdlTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acHzdlTab1:initTableView()
    local vo = acHzdlVoApi:getAcVo()
    local cfg=vo.acCfg
    self.imgTb=acHzdlVoApi:getVImg()[vo.acCfg.appear]

    local function xxfun()
        self:stopEff()
    end
    local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),xxfun)
    maskSp:setContentSize(CCSizeMake(640,G_VisibleSizeHeight))
    maskSp:setAnchorPoint(ccp(0,0))
    maskSp:setPosition(9999,0)
    maskSp:setOpacity(0)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-20)
    self.bgLayer:addChild(maskSp,20)
    self.maskSp=maskSp

    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create(self.imgTb[1])
    local bkg2=CCSprite:create(self.imgTb[2])
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(backSprite)

    bkg2:setAnchorPoint(ccp(0.5,1))
    bkg2:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160-backSprite:getContentSize().height)
    self.bgLayer:addChild(bkg2)
    local bkg2H=bkg2:getContentSize().height

    local bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hzdl_shipei.png",CCRect(5, 5, 1, 1),function()end)
    bkg3:setContentSize(CCSizeMake(640,bkg2:getPositionY()-bkg2H-5))
    bkg3:setAnchorPoint(ccp(0,1))
    bkg3:setPosition(0,bkg2:getPositionY()-bkg2H)
    self.bgLayer:addChild(bkg3)

    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp1:setAnchorPoint(ccp(0,0))
    lineSp1:setPosition(0,5)
    backSprite:addChild(lineSp1)

    local titleSp = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg3.png")
    titleSp:setAnchorPoint(ccp(0.5,1))
    titleSp:setPosition(bkg2:getContentSize().width*0.5,bkg2H+10)
    bkg2:addChild(titleSp)

    local titleLb=GetTTFLabel(getlocal("ac_hzdl_lb5"),G_getLS(25,20))
    titleLb:setPosition(titleSp:getContentSize().width*0.5,titleSp:getContentSize().height*0.5)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleSp:addChild(titleLb)
    self.titleLb=titleLb

    local titleLb2=GetTTFLabel(getlocal("ac_hzdl_lb6"),G_getLS(25,20))
    titleLb2:setPosition(titleSp:getContentSize().width*0.5,-2)
    titleLb2:setAnchorPoint(ccp(0.5,1))
    titleSp:addChild(titleLb2)
    titleLb2:setColor(ccc3(243,209,92))
    self.titleLb2=titleLb2

    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(1,0.5))
    goldIcon1:setPosition(60,bkg2H-5)
    bkg2:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cfg.refreshPrice, 25)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(goldIcon1:getPositionX(),goldIcon1:getPositionY())
    bkg2:addChild(costLb1)

    local scale=0.6
    local goldIcon2 = CCSprite:createWithSpriteFrameName("ac_hzdl_item_icon.png")
    goldIcon2:setScale(scale)
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(bkg2:getContentSize().width-55,goldIcon1:getPositionY()-20)
    bkg2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(vo.coin, 30)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(goldIcon2:getPositionX(),goldIcon2:getPositionY())
    bkg2:addChild(costLb2)
    self.hasLb=costLb2

    local function btnClick(tag,object)
        local costNum=cfg.refreshPrice
        if costNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum,nil)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hzdl then
                acHzdlVoApi:updateData(sData.data.hzdl)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jhsr_lb7"),30)
                playerVoApi:setGems(playerVoApi:getGems()-costNum)
                self:updateUI()
                G_dadian2("ac_hzbz_sx")
            end
        end
        socketHelper:hzdl_refpool(getRawardCallback)
    end 

    local refreshItem=GetButtonItem("ac_hzdl_btn1.png","ac_hzdl_btn2.png","ac_hzdl_btn2.png",btnClick,1,getlocal("dailyTaskFlush"),G_getLS(22,18),11)
    refreshItem:setAnchorPoint(ccp(0.5,0.5))
    local refreshBtn=CCMenu:createWithItem(refreshItem);
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    refreshBtn:setPosition(goldIcon1:getPositionX(),goldIcon1:getPositionY()-35)
    bkg2:addChild(refreshBtn)
    
    local acVo = acHzdlVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_hzdl_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
    backSprite:addChild(menuDesc,1) 

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,450), nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    -- self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, G_is5x(310,135)))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:initShenHe()
    self:initBtn()
    self:updateUI()
end

function acHzdlTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, 450)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local bkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        bkgSp:setContentSize(CCSizeMake(640,450))
        bkgSp:setOpacity(0)
        bkgSp:setAnchorPoint(ccp(0,0))
        bkgSp:setPosition(0,0)
        cell:addChild(bkgSp)

        local vo=acHzdlVoApi:getAcVo()
        local cfg=vo.acCfg
        local posTb=self.posTb

        self.itemTb={}

        local allTb=acHzdlVoApi:getPoolTb()
        for k,v in pairs(vo.pool) do
            local ix1=v[3]
            local ix2=v[1]
            local award=allTb[ix1][ix2]
            local iconSize= k==5 and 100 or (k==10 and 120 or 80)
            local icon,iconScale=G_getItemIcon(award,iconSize,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(posTb[k][1],posTb[k][2]+self.addH)
            bkgSp:addChild(icon,3)
            table.insert(self.itemTb,icon)

            -- if k==10 then
            --     local iconBg = CCSprite:createWithSpriteFrameName("Icon_BG.png")
            --     iconBg:setScale(150/iconBg:getContentSize().height)
            --     iconBg:setAnchorPoint(ccp(0.5,0.5))
            --     iconBg:setPosition(icon:getPositionX(),icon:getPositionY())
            --     bkgSp:addChild(iconBg,1)
            -- end

            local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)

            if v[2]==1 then
                local itemMaskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
                itemMaskSp:setContentSize(CCSizeMake(icon:getContentSize().width,icon:getContentSize().height))
                -- itemMaskSp:setOpacity(0)
                itemMaskSp:setAnchorPoint(ccp(0,0))
                itemMaskSp:setPosition(0,0)
                icon:addChild(itemMaskSp)
            end

            if k==9 then
            elseif k==10 then
            end
        end

        local function setFun(tag,object)
            local function callBack(id)
                local function getRawardCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.hzdl then
                        acHzdlVoApi:updateData(sData.data.hzdl)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hzdl_lb9"),30)
                        self:updateUI()
                    end
                end
                socketHelper:hzdl_luck(id,getRawardCallback)
            end
            local sd=acHzdlSelectDialog:new()
            local list=FormatItem(cfg.poolReward[1],true,true)
            sd:init(list,self.layerNum+1,callBack,self.isSelted)
        end
        local setBtn = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hzdl_xx_bkg.png",CCRect(20, 20, 1, 1),setFun)
        setBtn:setContentSize(CCSizeMake(150,50))
        -- setBtn:setOpacity(0)
        setBtn:setAnchorPoint(ccp(0.5,0.5))
        setBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        setBtn:setPosition(G_VisibleSizeWidth*0.5,250)

        if cfg.bigRewardLimit>vo.bigrd then
            cell:addChild(setBtn)
        end

        local titleLb=GetTTFLabel(getlocal("ac_hzdl_lb12"),G_getLS(25,20))
        titleLb:setPosition(setBtn:getContentSize().width*0.5,setBtn:getContentSize().height*0.5)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setColor(ccc3(25, 255, 214))
        setBtn:addChild(titleLb)

        local descLb = GetTTFLabelWrap(getlocal("ac_hzdl_lb13",{cfg.blessShow*100}), G_getLS(22,18), CCSizeMake(350, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0.5, 1))
        descLb:setPosition(G_VisibleSizeWidth*0.5, 210)
        cell:addChild(descLb)
        descLb:setColor(G_getLS(G_ColorYellow,G_ColorRed))
        
        if vo.luck==nil or vo.luck==0 and self.isSelted==false then
            setFun()
            self.isSelted=true
        end

        local sign=LuaCCScale9Sprite:createWithSpriteFrameName("acJpbl_choose.png",CCRect(28,28,55,55),function () end)
        sign:setAnchorPoint(ccp(0.5,0.5))
        bkgSp:addChild(sign,9)
        self.sign=sign
        self:setChooseFrame()

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acHzdlTab1:initBtn()
    local vo=acHzdlVoApi:getAcVo()
    local cfg=vo.acCfg

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local isFree=vo.free
        local costNum=tag==1 and cfg.cost1 or cfg.cost2[vo.cost2Idx]

        if isFree==0 and costNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum,nil)
            return
        end

        local num=tag==1 and 1 or cfg.costMul-vo.cost2Idx+1
        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hzdl then
                local oldPoolTb=vo.pool
                acHzdlVoApi:updateData(sData.data.hzdl)
                local newPoolTb=vo.pool

                local curIdx=1
                local isAll0=true
                for k,v in pairs(newPoolTb) do
                    if v[2]~=oldPoolTb[k][2] then
                        curIdx=k
                    end
                    if v[2]==1 then
                        isAll0=false
                    end
                end
                --如果所有的奖励都没抽过，说明索引是之前最后一个没抽的
                if isAll0==true then
                    for k,v in pairs(oldPoolTb) do
                        if v[2]==0 then
                            curIdx=k
                        end
                    end
                end

                local showReward=sData.data.hzdl.r
                if isFree==0 then
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                end

                if base.harmonyversion==1  and sData.data.hzdl.hReward then
                    local rd2=FormatItem(sData.data.hzdl.hReward[1])
                    local rd=rd2[1]
                    table.insert(showReward,sData.data.hzdl.hReward[1])
                end
                self.showReward=showReward
                self:playAction(curIdx)

                local type=1
                if isFree==0 then
                    if cfg.bigRewardLimit>vo.bigrd then
                        type=2
                    else
                        type=3
                    end
                end
                G_dadian2("ac_hzbz_"..type,num)
            end
        end
        socketHelper:hzdl_lottery(num,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,22,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,15))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local cost1=cfg.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,22,12)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,15))
    self.bgLayer:addChild(btn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cfg.cost2[vo.cost2Idx], 25)
    self.costLb2=costLb2
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    --history
    -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("ac_common_log.png","ac_common_log.png","ac_common_log.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,200))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    -- lastLb2:setColor(ccc3(12,255,0))

    --reward
    local PosY2 = 20
    local function rewardShowHandler()
        local vo=acHzdlVoApi:getAcVo()
        local award=cfg.poolReward[1]
        local award2=cfg.poolReward[2]
        local award3=cfg.poolReward[3]
        local award4=cfg.poolReward[4]
        local titleStr=getlocal("ac_hzdl_lb1")
        local titleStr2=getlocal("ac_hzdl_lb2")
        local titleStr3=getlocal("ac_hzdl_lb3")
        local titleStr4=getlocal("ac_hzdl_lb4")
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2,titleStr3,award3,titleStr4,award4)
    end
    local rewardShowBtn=GetButtonItem("ac_common_reward.png","ac_common_reward.png","ac_common_reward.png",rewardShowHandler,11,nil,nil)
    rewardShowBtn:setScale(0.8)
    rewardShowBtn:setAnchorPoint(ccp(0.5,0))
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardShowMenu:setPosition(G_VisibleSizeWidth-70,heroMenu:getPositionY())
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),20,CCSize(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardShowLb:setPosition(G_VisibleSizeWidth-70,heroMenu:getPositionY())
    rewardShowLb:setAnchorPoint(ccp(0.5,1))
    -- rewardShowLb:setColor(ccc3(12,255,0))
    self.bgLayer:addChild(rewardShowLb)

    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_line.png")
    lineSp1:setAnchorPoint(ccp(0.5,0))
    lineSp1:setScale(1.2)
    lineSp1:setPosition(G_VisibleSizeWidth*0.5,165)
    self.bgLayer:addChild(lineSp1)
end

function acHzdlTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[2] and v[2]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
                  end
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                end
                    local rdTb=FormatItem2(v[3][1])
                  for m,n in pairs(rdTb) do
                      table.insert(reward,n)
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:hzdl_getReportLog(callback)
end

function acHzdlTab1:initShenHe()
    local vo=acHzdlVoApi:getAcVo()
    local cfg=vo.acCfg
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acHzdlVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=""

        local shenheLb=getlocal("sh_ac_hzdl_tab1_desc",{reward.name})
        local shenHedescLb=GetTTFLabel(shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,130))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_hzdl_tab1_info5",{reward.name}),getlocal("sh_ac_hzdl_tab1_info4",{reward.name}),"\n",getlocal("sh_ac_hzdl_tab1_info3",{reward.name}),"\n",getlocal("sh_ac_hzdl_tab1_info2",{reward.name}),getlocal("sh_ac_hzdl_tab1_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_hzdl_btn1",{1})
        self.btnLab2=""
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_hzdl_tab1_info4"),getlocal("ac_hzdl_tab1_info3"),getlocal("ac_hzdl_tab1_info2"),getlocal("ac_hzdl_tab1_info1"),"\n"}
    end
end

function acHzdlTab1:updateUI()
    local vo = acHzdlVoApi:getAcVo()
    local cfg=vo.acCfg
    
    self.tv:reloadData()

    self.btnItem1:setEnabled(true)
    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
    self.goldIcon1:setVisible(true)
    self.costLb1:setVisible(true)
    self.btnItem2:setEnabled(true)

    if vo.free==1 then
        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
        self.costLb1:setVisible(false)
        self.goldIcon1:setVisible(false)
        self.btnItem2:setEnabled(false)
    else
        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
        self.goldIcon1:setVisible(true)
        self.costLb1:setVisible(true)
        self.btnItem2:setEnabled(true)
    end

    local tenStr
    local lastNum=cfg.costMul-vo.cost2Idx+1
    local costNum=cfg.cost2[vo.cost2Idx]
    self.costLb2:setString(costNum)
    if base.harmonyversion==1 then
        tenStr=getlocal("sh_active_Tankjianianhua_btnLab",{lastNum})
        tolua.cast(self.btnItem2:getChildByTag(12),"CCLabelTTF"):setString(tenStr)
    else
        tenStr=getlocal("ac_hzdl_btn1",{lastNum})
        tolua.cast(self.btnItem2:getChildByTag(12),"CCLabelTTF"):setString(tenStr)
    end

    local tStr= cfg.bigRewardLimit>vo.bigrd and "ac_hzdl_lb16" or "ac_hzdl_lb17"
    self.titleLb:setString(getlocal(tStr))
    self.titleLb2:setString(getlocal("ac_hzdl_lb6",{math.max(cfg.bigRewardLimit-vo.bigrd,0)}))
    self.hasLb:setString(vo.coin)
end

function acHzdlTab1:playAction(targetIdx)
    self.delay=0.01
    self.targetIdx=targetIdx+1

    self.maskSp:setPosition(0,0)
    self:moveToNext()
end

function acHzdlTab1:setChooseFrame()
    local sign = self.sign
    local pos=self.posTb
    local curIdx = self.curIdx

    if(curIdx==#self.posTb+1)then
        curIdx=1
    end

    if(sign)then
        sign:setPosition(ccp(pos[curIdx][1],pos[curIdx][2]+self.addH))
        if(curIdx==5)then
            sign:setContentSize(CCSizeMake(130,130))
        elseif(curIdx==10)then
            sign:setContentSize(CCSizeMake(150,150))
        else
            sign:setContentSize(CCSizeMake(100,100))
        end
    end
end

function acHzdlTab1:stopEff()
    self.sign:stopAllActions()
    self.curIdx=math.max(self.targetIdx-1,1)
    self.maskSp:setPosition(9999,0)
    
    FormatItem2(self.showReward,true,true)
    self:updateUI()
end

function acHzdlTab1:moveToNext()
    local pos=self.posTb

    self:setChooseFrame()
    self.curIdx=self.curIdx+1

    self.delay=self.delay+0.015
    if(self.delay>0.3 and self.curIdx==self.targetIdx)then
        local  function callFun3()
            self:stopEff()
        end 
        local fadeIn3=CCFadeIn:create(0.5)
        local fadeOut3=CCFadeOut:create(0.5)
        local subfunc3=CCCallFunc:create(callFun3);
        local carray3=CCArray:create()
        carray3:addObject(fadeIn3)
        carray3:addObject(fadeOut3)
        carray3:addObject(subfunc3)
        local seq3=CCSequence:create(carray3)
        self.sign:runAction(seq3)


        return
    end

    if(self.curIdx>#pos)then
        self.curIdx=1
    end

    local function nextCallback()
        self:moveToNext()
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create(self.delay)
    acArr:addObject(delay)
    local move=CCMoveTo:create(0.001,ccp(pos[self.curIdx][1],pos[self.curIdx][2]+self.addH))
    acArr:addObject(move)
    local callFunc2=CCCallFuncN:create(nextCallback)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.sign:runAction(seq)
end

function acHzdlTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
