acEquipSearchTab1={}

function acEquipSearchTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    self.bgLayer=nil
    self.onceBtn=nil
    self.tenBtn=nil
    self.backBg=nil
    self.flicker=nil
    self.spSize=G_is5x(80, 60)
    self.spTab={}
    self.descLb=nil

    self.btnLab1=""
    self.btnLab2=""
    self.getRewardTitle=""
    self.infoTb={}
    self.isV=true

    return nc
end

function acEquipSearchTab1:init(layerNum,selectedTabIndex,acEquipSearchDialog)
    self.layerNum=layerNum
    self.selectedTabIndex=selectedTabIndex
    self.acEquipSearchDialog=acEquipSearchDialog
    self.bgLayer=CCLayer:create()

    local bkgSp=G_addSp_noPlist(self.bgLayer, "public/acEquipSearch_new_bkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1)})
    G_addOneEff(bkgSp, ccp(320, 526), 10, "acEquipSearch_new_gqEff", {delay=0.1, isblend=true})

    self:initShenHe()
    self:initDesc()
    self:initAwardPool()
    self:initSearch()
    return self.bgLayer
end

function acEquipSearchTab1:initDesc()
    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    titleBg:setContentSize(CCSizeMake(G_VisibleSize.width-60,40))
    titleBg:setAnchorPoint(ccp(0,0))
    titleBg:setPosition(ccp(G_getLS(100,20),G_VisibleSize.height-85-80-43))
    self.bgLayer:addChild(titleBg,1)
    titleBg:setOpacity(0)

    local descStr
    if acEquipSearchVoApi:acIsStop()==true then
        descStr=getlocal("activity_equipSearch_time_end")
    else
        descStr=acEquipSearchVoApi:getTimeStr()
        descStr2=acEquipSearchVoApi:getRewardTimeStr( )
    end
    if acEquipSearchVoApi:acIsStop()==true then
        self.descLb=GetTTFLabelWrap(descStr,G_getLS(22,16),CCSizeMake(titleBg:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        self.descLb:setAnchorPoint(ccp(0,0.5))
        self.descLb:setPosition(ccp(15,titleBg:getContentSize().height/2))
        titleBg:addChild(self.descLb,2)
    else
        local moveBgStarStr = G_LabelRollView(CCSizeMake(titleBg:getContentSize().width-100,titleBg:getContentSize().height-10),descStr,G_getLS(22,16),kCCTextAlignmentLeft,G_ColorGreen,nil,descStr2,G_ColorYellowPro,2,2,2,nil)
        moveBgStarStr:setAnchorPoint(ccp(0,0))
        moveBgStarStr:setPosition(ccp(15,5))
        titleBg:addChild(moveBgStarStr,2)
    end
    local function onClickDesc()
        -- local colorTab={nil,G_ColorYellow,G_ColorYellow,G_ColorWhite,G_ColorWhite,G_ColorYellow,G_ColorWhite,nil}
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.infoTb,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local descBtnItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",onClickDesc)
    descBtnItem:setAnchorPoint(ccp(0.5,0.5))
    local descBtn=CCMenu:createWithItem(descBtnItem)
    descBtn:setAnchorPoint(ccp(0.5,0.5))
    descBtn:setPosition(ccp(G_SW-50, G_SH-186))
    descBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(descBtn,2)

end

function acEquipSearchTab1:initAwardPool()
    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    self.backBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    self.backBg:setContentSize(CCSizeMake(G_SW,G_SH-250-300))
    self.backBg:setAnchorPoint(ccp(0,0))
    self.backBg:setPosition(ccp(0,250))
    self.bgLayer:addChild(self.backBg,1)
    self.backBg:setOpacity(0)

    self.spTab={}
    local awardPool=acEquipSearchVoApi:getEquipSearchPool() or {}
    local function addItem(idx, px, py)
        local v=awardPool[idx]
        local function touch()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local content=acEquipSearchVoApi:formatContent(idx)
            print("jldfsjfldsjfls", content)
            G_dayin(content)
            if content and SizeOfTable(content)>0 then
                smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_equipSearch_reward_include"),content,true,true,self.layerNum+1,nil,nil,nil,true)
            end

        end
        if v.aid then
            local icon

            local aid=v.aid
            local eType=string.sub(aid,1,1)
            if eType=="a" then
                icon=accessoryVoApi:getAccessoryIcon(aid,80,100,touch)
            elseif eType=="f" then
                icon=accessoryVoApi:getFragmentIcon(aid,80,100,touch)
            elseif eType=="p" then
                local pic=accessoryCfg.propCfg[aid].icon
                icon=LuaCCSprite:createWithSpriteFrameName(pic,touch)
            end
            if icon then
                icon:setAnchorPoint(ccp(0.5,0.5))
                local scale=self.spSize/icon:getContentSize().width
                icon:setScale(scale)
                icon:setPosition(ccp(px,py))
                icon:setTouchPriority(-(self.layerNum-1)*20-4)

                G_addSp(self.backBg, ccp(px,py), "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5), scale=scale, childNum=0})
                self.backBg:addChild(icon,1)
                table.insert(self.spTab,idx,icon)
            end
        end
    end
    local sx=G_is5x(35, 100)
    local space=self.spSize+20
    local hspace=G_getLS(space-5,space)
    local backH=G_getH(self.backBg)+35
    for i=1,6 do
        local px=sx+self.spSize/2+((i-1)%6)*space
        addItem(i, px, backH)
        addItem(i+6, px, backH-hspace*5)
    end
    for j=1,4 do
        local px1=self.spSize*0.5+sx
        local px2=self.spSize*0.5+sx+5*space
        addItem(j+12, px1, backH-hspace*j)
        addItem(j+16, px2, backH-hspace*j)
    end

end

function acEquipSearchTab1:initSearch()
    local cfg=acEquipSearchVoApi:getEquipSearchCfg()
    local oneCost=cfg.oneCost
    local tenCost=cfg.tenCost

    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local costBg1=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    costBg1:setContentSize(CCSizeMake(370,100))
    costBg1:setAnchorPoint(ccp(0,0.5))
    costBg1:setPosition(ccp(30,188))
    self.bgLayer:addChild(costBg1,1)

    local searchLb1
    -- if self.alignType==kCCTextAlignmentCenter then
        searchLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{oneCost[1]}),25,CCSizeMake(costBg1:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        searchLb1:setAnchorPoint(ccp(0.5,0.5))
        searchLb1:setPosition(ccp(costBg1:getContentSize().width*0.5,costBg1:getContentSize().height-30))
    -- else
        -- searchLb1,lbHeight=G_getRichTextLabel(self.searchLab1,nil,25,costBg1:getContentSize().width-100,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
        -- searchLb1:setAnchorPoint(ccp(0.5,1))
        -- searchLb1:setPosition(ccp(costBg1:getContentSize().width*0.5,costBg1:getContentSize().height-30+lbHeight*0.5))
    -- end
    costBg1:addChild(searchLb1,2)

    local scale=0.7
    local iconSize=30
    local gemIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon1:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon1:getContentSize().width
    local hPos=gemIcon1:getContentSize().height/2*scale+10
    gemIcon1:setScale(scale)
    gemIcon1:setPosition(ccp(costBg1:getContentSize().width/2,hPos))
    costBg1:addChild(gemIcon1,2)

    -- local needLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_need"),22,CCSizeMake(costBg1:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local needLb1=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb1:setAnchorPoint(ccp(1,0.5))
    needLb1:setPosition(ccp(costBg1:getContentSize().width/2-iconSize/2,hPos))
    costBg1:addChild(needLb1,2)
    needLb1:setColor(G_ColorYellowPro)

    local costLb1=GetTTFLabel(oneCost[2],22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(costBg1:getContentSize().width/2+iconSize/2,hPos))
    costBg1:addChild(costLb1,2)
    costLb1:setColor(G_ColorYellowPro)

    local costBg2=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    costBg2:setContentSize(CCSizeMake(370,100))
    costBg2:setAnchorPoint(ccp(0,0.5))
    costBg2:setPosition(ccp(30,82))
    self.bgLayer:addChild(costBg2,1)

    local searchLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{tenCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    searchLb2:setAnchorPoint(ccp(0.5,0.5))
    searchLb2:setPosition(ccp(costBg2:getContentSize().width*0.5,costBg2:getContentSize().height-30))
    costBg2:addChild(searchLb2,2)

    local lSpace=45
    local gemIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon2:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon2:setScale(scale)
    gemIcon2:setPosition(ccp(costBg2:getContentSize().width/2-lSpace,hPos))
    costBg2:addChild(gemIcon2,2)

    -- local needLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_need"),22,CCSizeMake(costBg2:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local needLb2=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb2:setAnchorPoint(ccp(1,0.5))
    needLb2:setPosition(ccp(costBg2:getContentSize().width/2-iconSize/2-lSpace,hPos))
    costBg2:addChild(needLb2,2)
    needLb2:setColor(G_ColorYellowPro)

    local costLb2=GetTTFLabel(tenCost[2][1],22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(costBg2:getContentSize().width/2+iconSize/2-lSpace,hPos))
    costBg2:addChild(costLb2,2)
    costLb2:setColor(G_ColorYellowPro)

    local costLb2x,costLb2y=costLb2:getPosition()
    local gemIcon3 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon3:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon3:setScale(scale)
    gemIcon3:setPosition(ccp(costLb2x+60+iconSize/2,hPos))
    costBg2:addChild(gemIcon3,2)

    local costLb3=GetTTFLabel(tenCost[2][2],22)
    costLb3:setAnchorPoint(ccp(0,0.5))
    costLb3:setPosition(ccp(costLb2x+60+iconSize,hPos))
    costBg2:addChild(costLb3,2)
    costLb3:setColor(G_ColorYellowPro)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((costLb2:getContentSize().width+iconSize+10)/line:getContentSize().width)
    line:setAnchorPoint(ccp(0,0.5))
    line:setPosition(ccp(costLb2x-iconSize,hPos))
    costBg2:addChild(line,5)


    

    
    local function searchHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acEquipSearchVoApi:checkCanSearch()==false then
            do return end
        end

        local cfg=acEquipSearchVoApi:getEquipSearchCfg()

        local oneCost=cfg.oneCost[2]
        local tenCost=cfg.tenCost[2][2]
        if tag==1 then
            local diffGems=oneCost-playerVoApi:getGems()
            if acEquipSearchVoApi:isSearchToday()==false then
                
            elseif diffGems>0 then
                GemsNotEnoughDialog(nil,nil,diffGems,self.layerNum+1,oneCost)
                do return end
            end
        else
            local diffGems2=tenCost-playerVoApi:getGems()
            if diffGems2>0 then
                GemsNotEnoughDialog(nil,nil,diffGems2,self.layerNum+1,tenCost)
                do return end
            end
        end

        local function searchCallback(fn,data)
            local isCost=acEquipSearchVoApi:isSearchToday()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local cfg=acEquipSearchVoApi:getEquipSearchCfg()
                local oneCost1=cfg.oneCost[2]
                local tenCost1=cfg.tenCost[2][2]
                if tag==1 then
                    if isCost==true then
                        playerVoApi:setValue("gems",playerVoApi:getGems()-oneCost1)
                    end
                else
                    playerVoApi:setValue("gems",playerVoApi:getGems()-tenCost1)
                end

                if sData.data.useractive and sData.data.useractive.equipSearch then
                    local equipSearch=sData.data.useractive.equipSearch
                    acEquipSearchVoApi:updateData(equipSearch)
                end

                if sData.data.equipSearch and sData.data.equipSearch.report and self and self.bgLayer then
                    local content={}
                    local report=sData.data.equipSearch.report or {}
                    for k,v in pairs(report) do
                        local awardTb=FormatItem(v[1]) or {}
                        for m,n in pairs(awardTb) do
                            local award=n or {}
                            local index=acEquipSearchVoApi:getIndexByNameAndNum(award.key,award.num)
                            table.insert(content,{award=award,point=v[2],index=index})
                            G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                        end
                    end
                    if tag==1 then
                        tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)

                        -- local awardIdx=content[1].index
                        -- if awardIdx and awardIdx>0 and self.spTab[awardIdx] then
                        --     self:showFlicker(self.spTab[awardIdx])
                        -- end
                    end
                    local bottomStr=""
                    if base.harmonyversion==1 and sData.data.equipSearch and sData.data.equipSearch.hReward then
                        local rd=FormatItem(sData.data.equipSearch.hReward[1])[1]
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
                    end
                    if content and SizeOfTable(content)>0 then
                        local function confirmHandler(awardIdx)
                            -- if awardIdx and awardIdx>0 and awardIdx then
                            --     if self.spTab[awardIdx] then
                            --         self:showFlicker(self.spTab[awardIdx])
                            --     end
                            -- else
                            --     self:hideFlicker()
                            -- end
                        end
                        smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),self.getRewardTitle,content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,bottomStr)
                    end
                end

                if self.acEquipSearchDialog then
                    self.acEquipSearchDialog:refresh()
                end
            end
        end
        local once=cfg.oneCost[1]
        local ten=cfg.tenCost[1]
        local function callFun(tag)
            if tag==1 then
                socketHelper:activeEquipsearch(1,searchCallback,once)
            elseif tag==2 then
                socketHelper:activeEquipsearch(1,searchCallback,ten)
            end
        end
        
        self:showRewardEff(callFun, tag)
    end
    -- self.onceBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",searchHandler,1)
    local textSize = G_getLS(22,18)
    self.onceBtn=GetButtonItem("ac_common_btn1.png","ac_common_btn2.png","ac_common_btn2.png",searchHandler,1,self.btnLab1,textSize,21)
    self.onceBtn:setAnchorPoint(ccp(0.5,0.5))
    local onceMune=CCMenu:createWithItem(self.onceBtn)
    onceMune:setAnchorPoint(ccp(0.5,0.5))
    onceMune:setPosition(ccp(self.bgLayer:getContentSize().width-self.onceBtn:getContentSize().width/2-25,188))
    onceMune:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(onceMune,1)

    self.tenBtn=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",searchHandler,2,self.btnLab2,textSize,22)
    self.tenBtn:setAnchorPoint(ccp(0.5,0.5))
    local tenMune=CCMenu:createWithItem(self.tenBtn)
    tenMune:setAnchorPoint(ccp(0.5,0.5))
    tenMune:setPosition(ccp(self.bgLayer:getContentSize().width-self.tenBtn:getContentSize().width/2-25,82))
    tenMune:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(tenMune,1)

    if acEquipSearchVoApi:checkCanSearch()==false then
        self.onceBtn:setEnabled(false)
        self.tenBtn:setEnabled(false)
        self:setShenHeBtnEnabled(false)
    else
        self:setShenHeBtnEnabled(true)
        self.onceBtn:setEnabled(true)
        self.tenBtn:setEnabled(true)

        if acEquipSearchVoApi:isSearchToday()==false then
            self:updataShenHe(true)
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
        else
            self:updataShenHe(false)
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)
        end
    end

    local function callBtn1()
        searchHandler(1)
    end

    local function callBtn2()
        searchHandler(2)
    end
    self.shBtn1=G_getShenHe_btn2(2,self.btnLab1,oneCost[2],callBtn1)
    self.shBtn1.btn:setAnchorPoint(ccp(0.5,0))
    self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
    self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-5)
    self.menuDesc1:setPosition(ccp(G_VisibleSizeWidth*0.25,40))
    self.bgLayer:addChild(self.menuDesc1,10)

    self.shBtn2=G_getShenHe_btn2(3,self.btnLab2,tenCost[2][2],callBtn2)
    self.shBtn2.btn:setAnchorPoint(ccp(0.5,0))
    self.menuDesc2=CCMenu:createWithItem(self.shBtn2.btn)
    self.menuDesc2:setTouchPriority(-(self.layerNum-1)*20-5)
    self.menuDesc2:setPosition(ccp(G_VisibleSizeWidth*0.75,40))
    self.bgLayer:addChild(self.menuDesc2,10)

    self.shenHedescLb=GetTTFLabel(self.shenheLb,25)
    self.shenHedescLb:setAnchorPoint(ccp(0.5,0))
    self.shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,160))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.shenHedescLb)

    costBg1:setVisible(self.isV)
    costBg2:setVisible(self.isV)
    self.onceBtn:setVisible(self.isV)
    self.tenBtn:setVisible(self.isV)

    self.menuDesc1:setVisible(not self.isV)
    self.menuDesc2:setVisible(not self.isV)
    self.shenHedescLb:setVisible(not self.isV)
end

function acEquipSearchTab1:showRewardEff(callBack, callTag)
    local layerNum=self.layerNum
    local type=1
    if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
        self.bgLayer:addChild(self.rewardLayer,3)
    end
    if self.addParticleTb then
        for k,v in pairs(self.addParticleTb) do
            if v and v.parent then
                v:removeFromParentAndCleanup(true)
                v = nil
            end 
        end
        self.addParticleTb = nil
    end
    
    if self.childLayer then
        self.childLayer:removeAllChildrenWithCleanup(true)
        self.childLayer:removeFromParentAndCleanup(true)
        self.childLayer = nil
    end
    self.childLayer = CCLayer:create()
    self.rewardLayer:addChild(self.childLayer)
    self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPosition(getCenterPoint(parent))
            starParticleS:setScale(1.5)
            parent:addChild(starParticleS,5)
            table.insert(self.addParticleTb,starParticleS)
        end
    end

    -- 抽奖的亮晶晶特效
    local function showBgParticle(parent,pos,order,color)
        if parent then
            local particleName = "public/superEquip/superEquipGetwhite.plist"
            if color == 2 then
                particleName = "public/superEquip/superEquipGetgreen.plist"
            elseif color == 3 then
                particleName = "public/superEquip/superEquipGetblue.plist"
            elseif color == 4 then
                particleName = "public/superEquip/superEquipGetpurple.plist"
            elseif color == 5 then
                particleName = "public/superEquip/superEquipGetyellow.plist"
            end
            local starParticleS = CCParticleSystemQuad:create(particleName)
            starParticleS:setPosition(pos)
            parent:addChild(starParticleS,order)
            table.insert(self.addParticleTb,starParticleS)
        end
    end
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    
    local acArr=CCArray:create()
    local function callback3()
        if callBack then
            callBack(callTag)
        end
    end
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.5)
    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)
end

function acEquipSearchTab1:showFlicker(icon)
    if newGuidMgr:isNewGuiding() then
        do return end
    end
    if self and self.backBg and icon then
        local px,py=icon:getPosition()
        -- px=px-4
        -- py=py+2
        if self.flicker==nil then
            local pzFrameName="acEquipSearch_new_rectEff1.png"
            self.flicker=CCSprite:createWithSpriteFrameName(pzFrameName)
            local m_iconScale=(self.spSize+8)/(self.flicker:getContentSize().width-26)
            local pzArr=CCArray:create()
            for kk=1,10 do
                local nameStr="acEquipSearch_new_rectEff"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.1)
            local animate=CCAnimate:create(animation)
            self.flicker:setAnchorPoint(ccp(0.5,0.5))
            self.flicker:setScaleX(m_iconScale)
            self.flicker:setScaleY(m_iconScale)
            self.flicker:setPosition(ccp(px,py))
            self.backBg:addChild(self.flicker,5)
            local repeatForever=CCRepeatForever:create(animate)
            self.flicker:runAction(repeatForever)
        else
            self.flicker:setPosition(ccp(px,py))
            if self.flicker:isVisible()==false then
                self.flicker:setVisible(true)
                local pzArr=CCArray:create()
                for kk=1,10 do
                    local nameStr="acEquipSearch_new_rectEff"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.1)
                local animate=CCAnimate:create(animation)
                local repeatForever=CCRepeatForever:create(animate)
                self.flicker:runAction(repeatForever)
            end
        end
    end
end
function acEquipSearchTab1:hideFlicker()
    if self and self.flicker then
        self.flicker:stopAllActions()
        self.flicker:setVisible(false)
    end
end

function acEquipSearchTab1:refresh()
    if self and self.bgLayer then
        if acEquipSearchVoApi:checkCanSearch()==false then
            self.onceBtn:setEnabled(false)
            self.tenBtn:setEnabled(false)

            self:setShenHeBtnEnabled(false)
        else
            self:setShenHeBtnEnabled(true)

            self.onceBtn:setEnabled(true)
            self.tenBtn:setEnabled(true)

            if acEquipSearchVoApi:isSearchToday()==false then
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
                self:updataShenHe(true)
            else
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)
                self:updataShenHe(false)
            end
        end

        if self.descLb then
            if acEquipSearchVoApi:acIsStop()==true then
                self.descLb:setString(getlocal("activity_equipSearch_time_end"))
            else
                local timeStr=acEquipSearchVoApi:getTimeStr()
                self.descLb:setString(timeStr)
            end
        end

    end
    
end

function acEquipSearchTab1:initShenHe()

    local ssx=G_VisibleSizeWidth*0.5
    local ssy=100
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acEquipSearchVoApi.acNameStr)
        local reward = FormatItem(rewardData)[1]
        local reward2 = G_clone(reward)
        reward2.num = reward2.num*10

        self.isV=false

        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_equipSearch_shenHeDesc",{reward.name})
        self.getRewardTitle=getlocal("sh_activity_equipSearch_total")
        self.infoTb={" ",getlocal("sh_activity_equipSearch_search_tip_7"),getlocal("sh_activity_equipSearch_search_tip_6",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_5",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_4",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_3",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_2",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_1",{reward.name})," "}
    else

        self.isV=true
        ssx=ssx+15
        ssy=ssy+100
        local cfg=acEquipSearchVoApi:getEquipSearchCfg()
        self.btnLab1=getlocal("activity_equipSearch_once_btn")
        self.btnLab2=getlocal("activity_equipSearch_ten_btn")
        self.shenheLb=""
        self.getRewardTitle=getlocal("activity_equipSearch_total")
        self.infoTb={" ",getlocal("activity_equipSearch_search_tip_6"),getlocal("activity_equipSearch_search_tip_5"),getlocal("activity_equipSearch_search_tip_4"),getlocal("activity_equipSearch_search_tip_3"),getlocal("activity_equipSearch_search_tip_2"),getlocal("activity_equipSearch_search_tip_1")," "}
    end

    local lbTb={self.btnLab1,self.btnLab2}
    local hisBtn=G_addHistoryBtn2(6,self.bgLayer,self.layerNum,ssx,ssy,lbTb, "ac_common_log.png",nil,true)
    hisBtn:setScale(0.8)
end

function acEquipSearchTab1:updataShenHe(isFree)
    if base.harmonyversion==1 and self.shBtn1 and self.shBtn2 then
        self.shBtn1:updata(isFree)
        self.shBtn2:setEnabled(not isFree)
    end    
end

function acEquipSearchTab1:setShenHeBtnEnabled(isShow)
    if base.harmonyversion==1 and self.shBtn1 and self.shBtn2 then
        self.shBtn1:setEnabled(isShow)
        self.shBtn2:setEnabled(isShow)
    end    
end

function acEquipSearchTab1:dispose()
    if self.flicker then
        self.flicker:stopAllActions()
    end
    self.flicker=nil
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    self.spTab=nil
    self.spSize=nil
    self.onceBtn=nil
    self.tenBtn=nil
    self.backBg=nil
    self.bgLayer=nil
    self.descLb=nil
    self=nil
end






