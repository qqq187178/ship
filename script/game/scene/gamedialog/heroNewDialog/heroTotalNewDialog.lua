
heroTotalNewDialog=commonDialog:new()

function heroTotalNewDialog:new(layerNum)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.isShowTip=false
    self.tipForHeroTrial = nil--将领寻访提示

    self.heroFreeTip=nil
    self.heroEquipFreeTip=nil

    self.tipForHeroEquipLab = nil--装备研究所
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroHonor.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroNew.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    --远征勋章
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

--设置或修改每个Tab页签
function heroTotalNewDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v

        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
    self.panelLineBg:setVisible(false)

end

function heroTotalNewDialog:initFunctionTb()
    self.heroTb1=heroVoApi:getHeroList()
    self.heroTb2=heroVoApi:getShowSoul()
    self.showList=self:getShowListData()
end

-- showType1:可招募 showType2:已招募 showType3:不可招募
function heroTotalNewDialog:getShowListData()
    local showList={}
    self.heroType1Num = 0
    for i,v in ipairs(self.heroTb2) do
        local sid = v.sid
        local num = v.num
        if num>=heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid] then
            v.showType=1
            table.insert(showList,v)
            self.heroType1Num = self.heroType1Num + 1
        end
    end

    for i,v in ipairs(self.heroTb1) do
        v.showType=2
        table.insert(showList,v)
    end

    for i,v in ipairs(self.heroTb2) do
        local sid = v.sid
        local num = v.num
        if num<heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid] then
            v.showType=3
            table.insert(showList,v)
        end
    end
    return showList
end

--设置对话框里的tableView
function heroTotalNewDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-130-100),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,100))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)

    if SizeOfTable(self.heroTb1)+SizeOfTable(self.heroTb2)==0 then
       local noHeroLb=GetTTFLabel(getlocal("noHero"),35)
        noHeroLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
        self.bgLayer:addChild(noHeroLb)
        noHeroLb:setColor(G_ColorGray)
        self.noHeroLb = noHeroLb
    end

    local heroNumLb=GetTTFLabel(getlocal("newhero_hero_num",{#self.heroTb1}),20)
    heroNumLb:setPosition(ccp(30,G_VisibleSizeHeight-95))
    heroNumLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(heroNumLb)
    self.heroNumLb=heroNumLb  
    
    local function callback1()
        if playerVoApi:getPlayerLevel()<20 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{20}),30)
            return
        end
        require "luascript/script/game/scene/gamedialog/heroNewDialog/heroRecruitNewDialog"
        local td=heroRecruitNewDialog:new(self.layerNum+1,self)
        local tbArr={}

        local str = getlocal("recruitTitle")
        if G_getBHVersion()==2 then
            str = getlocal("newrecruitTitle")
        end

        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,str,true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",callback1,nil,getlocal("recruitTitle"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setScale(0.9)
    local btnMenu1=CCMenu:createWithItem(btnItem1);
    btnMenu1:setTouchPriority(-(self.layerNum-1)*20-3);
    btnMenu1:setPosition(ccp(82,55))
    self.bgLayer:addChild(btnMenu1)

    local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
    tipSp:setAnchorPoint(CCPointMake(1,0.5))
    tipSp:setPosition(ccp(btnItem1:getContentSize().width+10,btnItem1:getContentSize().height-10))
    btnItem1:addChild(tipSp)
    tipSp:setVisible(false)
    self.heroFreeTip = tipSp

    if base.he==1 then
        local function callBack4()
            local function openEquipLab( ... )
                -- heroEquipVoApi:openEquipLabDialog(self.layerNum+1)

                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroEquipLabNewDialog" 
                local td=heroEquipLabNewDialog:new(nil,nil,self)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("equip_lab_title"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
            
            local function callbackHandler4(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end
                    openEquipLab()
                end
            end
            if heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true then
                socketHelper:getHeroEquip(callbackHandler4)
            else
                openEquipLab()
            end
        end

        local fsize=25
        if G_getCurChoseLanguage()=="fr" then
            fsize=20
        end

        -- local heroEquipLab={icon="heroEquipLabIcon.png",nameKey="equip_lab_title",callBack=callBack4,callBack2=callBack14,flag = 6}
        local equipOpenLv=base.heroEquipOpenLv or 30
        if playerVoApi:getPlayerLevel()>=equipOpenLv then
            local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",callBack4,nil,getlocal("equip_lab_title"),fsize)
            btnItem2:setAnchorPoint(ccp(0.5,0.5))
            btnItem2:setScale(0.9)
            local btnMenu2=CCMenu:createWithItem(btnItem2);
            btnMenu2:setTouchPriority(-(self.layerNum-1)*20-3);
            btnMenu2:setPosition(ccp(242,55))
            self.bgLayer:addChild(btnMenu2)  

            local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
            tipSp:setAnchorPoint(CCPointMake(1,0.5))
            tipSp:setPosition(ccp(btnItem2:getContentSize().width+10,btnItem2:getContentSize().height-10))
            btnItem2:addChild(tipSp)
            tipSp:setVisible(false)
            self.heroEquipFreeTip = tipSp
        end
    end

    ------------------------------------------------------------------------------------------------------------
    ------严重预警，将领试炼opendialog的逻辑如果更改，则global内的G_gotoDialog需要同步修改----------
    ------------------------------------------------------------------------------------------------------------
    if base.heroTrial==1 and playerVoApi:getPlayerLevel()>=heroTrialVoApi:getLevelLimit() then
        local taskList = heroTrialVoApi:getTaskList()
        local selectedTask = heroTrialVoApi:getSelectedTask()
        local function callBack5()
            local function showDialog()
                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroTrialNewDialog"
                local td=heroTrialNewDialog:new(self)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroTrial_title"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
          
            local taskList = heroTrialVoApi:getTaskList()
            local selectedTask = heroTrialVoApi:getSelectedTask()
            if selectedTask ==nil and (taskList == nil  or  SizeOfTable(taskList) == 0) then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        showDialog()
                    end
                end
                socketHelper:heroTrialDataGet(0,0,onRequestEnd)
            elseif selectedTask ~= nil then
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data.annealog then
                            heroTrialVoApi:updateHelpList(sData.data.annealog)
                        end
                        showDialog()
                    end
                end
                socketHelper:heroTrialDataGet(3,nil,onRequestEnd)
            else
                showDialog()
            end
        end
        local btnItem3=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",callBack5,nil,getlocal("heroTrial_title"),25)
        btnItem3:setAnchorPoint(ccp(0.5,0.5))
        btnItem3:setScale(0.9)
        local btnMenu3=CCMenu:createWithItem(btnItem3);
        btnMenu3:setTouchPriority(-(self.layerNum-1)*20-3);
        btnMenu3:setPosition(ccp(403,55))
        self.bgLayer:addChild(btnMenu3)  
    end

    local function callback4()
        self:close()
    end
    local btnItem4=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",callback4,nil,getlocal("fight_close"),25)
    btnItem4:setAnchorPoint(ccp(0.5,0.5))
    btnItem4:setScale(0.9)
    local btnMenu4=CCMenu:createWithItem(btnItem4);
    btnMenu4:setTouchPriority(-(self.layerNum-1)*20-3);
    btnMenu4:setPosition(ccp(564,55))
    self.bgLayer:addChild(btnMenu4)

    self:refreshTips()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroTotalNewDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.showList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(625,152)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(285, 100, 10, 5)

        local backSprie =CCSprite:createWithSpriteFrameName("hero_new_list_bg.png")
        backSprie:setAnchorPoint(ccp(0,0));
        cell:addChild(backSprie,1)

        local heroData=self.showList[idx+1]

        if(heroData.showType==1)then
            local sVo = heroData
            local hid =heroCfg.soul2hero[sVo.sid]

            local mIcon=heroVoApi:getHeroIcon(hid,1,false,nil,true)
            mIcon:setAnchorPoint(ccp(0,0.5))
            mIcon:setPosition(ccp(28,backSprie:getContentSize().height/2))
            backSprie:addChild(mIcon)
            mIcon:setScale(0.6)

            local nameLb=GetTTFLabel(getlocal(heroListCfg[hid].heroName),20)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(mIcon:getContentSize().width,backSprie:getContentSize().height-35))
            backSprie:addChild(nameLb)

            local sid=heroData.sid
            local num = heroData.num
            local maxNum=heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid]
            local str = num.."/"..maxNum

            AddProgramTimer(backSprie,ccp(290,50),10,12,str,"hero_new_bar2.png","hero_new_bar1.png",11,1,_,_,20)
            local timerSprite = tolua.cast(backSprie:getChildByTag(10),"CCProgressTimer")
            timerSprite:setPercentage(num*100/maxNum)
            local proLb=tolua.cast(timerSprite:getChildByTag(12),"CCLabelTTF")
            -- proLb:setScaleX(1/0.6)

            if num>=heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid] then
                local function callBack()
                    local function callbackFusion(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            local hid=heroCfg.soul2hero[sid]
                            local hData={h={}}
                            hData.h[hid]=heroListCfg[hid].fusion.p
                            local heroTb=FormatItem(hData)
                            if heroTb and heroTb[1] then
                                G_recruitShowHero(1,heroTb[1],self.layerNum+1)
                            end
                            self:refresh()
                            heroVoApi:getNewHeroChat(hid)
                        end
                    end
                    socketHelper:heroFusion(hid,callbackFusion)
                end
                local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",callBack,nil,getlocal("recruit"),25)
                selectAllItem:setAnchorPoint(ccp(1,0.5))
                selectAllItem:setScale(0.8)
                local selectAllBtn=CCMenu:createWithItem(selectAllItem);
                selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
                selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-20,backSprie:getContentSize().height/2))
                backSprie:addChild(selectAllBtn)
            end

            local height = backSprie:getContentSize().height
            local borderFlame1 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
            borderFlame1:setScaleX(1.65)
            borderFlame1.positionType=kCCPositionTypeFree
            borderFlame1:setPosition(ccp((G_VisibleSizeWidth - 60)/2,0))
            backSprie:addChild(borderFlame1)
            local borderFlame2 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
            borderFlame2:setScaleX(1.65)
            borderFlame2.positionType=kCCPositionTypeFree
            borderFlame2:setPosition(ccp((G_VisibleSizeWidth - 60)/2,height - 5))
            backSprie:addChild(borderFlame2)
            local borderFlame3 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
            borderFlame3:setScaleY(0.35)
            borderFlame3.positionType=kCCPositionTypeFree
            borderFlame3:setPosition(ccp(5,height/2))
            backSprie:addChild(borderFlame3)
            local borderFlame4 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
            borderFlame4:setScaleY(0.35)
            borderFlame4.positionType=kCCPositionTypeFree
            borderFlame4:setPosition(ccp(G_VisibleSizeWidth - 20,height/2))
            backSprie:addChild(borderFlame4)
            self.flameTb={borderFlame1,borderFlame2,borderFlame3,borderFlame4}
        elseif heroData.showType==2 then
            local curHero=heroVoApi:getCurrentHonorHero()
            if(curHero and curHero.hid==heroData.hid)then
                local height = backSprie:getContentSize().height
                local borderFlame1 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
                borderFlame1:setScaleX(1.65)
                borderFlame1.positionType=kCCPositionTypeFree
                borderFlame1:setPosition(ccp((G_VisibleSizeWidth - 60)/2,0))
                backSprie:addChild(borderFlame1)
                local borderFlame2 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
                borderFlame2:setScaleX(1.65)
                borderFlame2.positionType=kCCPositionTypeFree
                borderFlame2:setPosition(ccp((G_VisibleSizeWidth - 60)/2,height - 5))
                backSprie:addChild(borderFlame2)
                local borderFlame3 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
                borderFlame3:setScaleY(0.35)
                borderFlame3.positionType=kCCPositionTypeFree
                borderFlame3:setPosition(ccp(5,height/2))
                backSprie:addChild(borderFlame3)
                local borderFlame4 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
                borderFlame4:setScaleY(0.35)
                borderFlame4.positionType=kCCPositionTypeFree
                borderFlame4:setPosition(ccp(G_VisibleSizeWidth - 20,height/2))
                backSprie:addChild(borderFlame4)
            end

            local mIcon=heroVoApi:getHeroIcon(heroData.hid,heroData.productOrder)
            mIcon:setAnchorPoint(ccp(0,0.5))
            mIcon:setPosition(ccp(28,backSprie:getContentSize().height/2))
            backSprie:addChild(mIcon)
            mIcon:setScale(0.6)
            local heroVo=heroData
            local nameStr=getlocal(heroListCfg[heroVo.hid].heroName)
            if  heroVoApi:isInQueueByHid(heroVo.hid) then
                nameStr=nameStr..getlocal("designate")
            end

            local xxx = 0
            local nameSize=20
            if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="fr" or  G_getCurChoseLanguage()=="nl" then
                nameSize=20
            end
            local nameLb=GetTTFLabel(nameStr,nameSize)
            local color=heroVoApi:getHeroColor(heroVo.productOrder)
            nameLb:setColor(color)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(xxx+mIcon:getContentSize().width,backSprie:getContentSize().height-50))
            backSprie:addChild(nameLb)
            -- local lvStr=G_LV()..heroData.level.."/"..G_LV()..heroCfg.heroLevel[heroData.productOrder]
            local lvLb=GetTTFLabel(getlocal("newhero_hero_level_num",{heroData.level,heroCfg.heroLevel[heroData.productOrder]}),20)
            lvLb:setAnchorPoint(ccp(0,0.5))
            lvLb:setPosition(ccp(xxx+mIcon:getContentSize().width,40))
            backSprie:addChild(lvLb)

            if(heroListCfg[heroData.hid] and heroListCfg[heroData.hid].throuh[heroData.productOrder] and heroListCfg[heroData.hid].throuh[heroData.productOrder].soul[heroListCfg[heroData.hid].fusionId])then
                local soulNum=heroVoApi:getSoulNumListBySid(heroListCfg[heroData.hid].fusionId)
                local throuhNum=heroListCfg[heroData.hid].throuh[heroData.productOrder].soul[heroListCfg[heroData.hid].fusionId]
                local soulLb=GetTTFLabel(getlocal("newhero_hero_soul_num",{soulNum,throuhNum}),20)
                soulLb:setAnchorPoint(ccp(0,0.5))
                soulLb:setPosition(ccp(340,40))
                backSprie:addChild(soulLb)
            else
                -- local soulNum=heroVoApi:getSoulNumListBySid(heroListCfg[heroData.hid].fusionId)
                -- -- local throuhNum=heroListCfg[heroData.hid].throuh[heroData.productOrder].soul[heroListCfg[heroData.hid].fusionId]
                -- local soulLb=GetTTFLabel(getlocal("newhero_hero_soul_num",{soulNum,0}),20)
                -- soulLb:setAnchorPoint(ccp(0,0.5))
                -- soulLb:setPosition(ccp(340,40))
                -- backSprie:addChild(soulLb)
            end
           

            local function callBack()
                if self.tv:getIsScrolled()==true then
                    do return end
                end
                require "luascript/script/game/scene/gamedialog/heroNewDialog/heroInfoNewDialog"
                local td=heroInfoNewDialog:new(heroData,self,self.layerNum+1,(idx+1-self.heroType1Num),self.heroTb1)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroManage"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)

                -- require "luascript/script/game/scene/gamedialog/heroNewDialog/heroInfoNewPageContainerDialog"
                -- local td=heroInfoNewPageContainerDialog:new(heroData,self,self.layerNum+1,(idx+1-self.heroType1Num),self.heroTb1)
                -- local tbArr={getlocal("accessory_title_1"),getlocal("accessory_title_3")}
                -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroManage"),true,self.layerNum+1)
                -- sceneGame:addChild(dialog,self.layerNum+1)
            end
            local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",callBack,nil,getlocal("alliance_list_check_info"),25)
            selectAllItem:setAnchorPoint(ccp(1,0.5))
            selectAllItem:setScale(0.8)
            local selectAllBtn=CCMenu:createWithItem(selectAllItem);
            selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-20,backSprie:getContentSize().height/2))
            backSprie:addChild(selectAllBtn)

            local isShow = self:getIsShowTipIcon(heroData)
            if(isShow and heroData.level>=20)then
                local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
                tipSp:setAnchorPoint(CCPointMake(1,1))
                tipSp:setPosition(ccp(610,110))
                backSprie:addChild(tipSp)
            end
      elseif heroData.showType==3 then
            local sVo = heroData
            local hid =heroCfg.soul2hero[sVo.sid]

            local mIcon=heroVoApi:getHeroIcon(hid,1,false,nil,true)
            mIcon:setAnchorPoint(ccp(0,0.5))
            mIcon:setPosition(ccp(28,backSprie:getContentSize().height/2))
            backSprie:addChild(mIcon)
            mIcon:setScale(0.6)

            local nameLb=GetTTFLabel(getlocal(heroListCfg[hid].heroName),20)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(mIcon:getContentSize().width,backSprie:getContentSize().height-35))
            backSprie:addChild(nameLb)


            local sid=heroData.sid
            local num = heroData.num
            local maxNum=heroListCfg[heroCfg.soul2hero[sid]].fusion.soul[sid]
            local str = num.."/"..maxNum

            AddProgramTimer(backSprie,ccp(290,50),10,12,str,"hero_new_bar2.png","hero_new_bar1.png",11,1,_,_,20)
            local timerSprite = tolua.cast(backSprie:getChildByTag(10),"CCProgressTimer")
            timerSprite:setPercentage(num*100/maxNum)
            local proLb=tolua.cast(timerSprite:getChildByTag(12),"CCLabelTTF")
        end 

       
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function heroTotalNewDialog:refresh()
    self.heroTb1=heroVoApi:getHeroList()
    self.heroTb2=heroVoApi:getShowSoul()
    self.showList=self:getShowListData()
    
    if(self.noHeroLb and #self.showList>0)then
        self.noHeroLb:setVisible(false)
    end

    if(#self.showList<5)then
        self.tv:reloadData() 
    else
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()     
        self.tv:recoverToRecordPoint(recordPoint)
    end

    self.heroNumLb:setString(getlocal("newhero_hero_num",{#self.heroTb1}))

    self:refreshTips()
end

function heroTotalNewDialog:refreshTips()
    if(self.heroEquipFreeTip)then
        local equipOpenLv=base.heroEquipOpenLv or 30
        if heroEquipVoApi:checkIfHasFreeLottery() == true and playerVoApi:getPlayerLevel()>=equipOpenLv then
            self.heroEquipFreeTip:setVisible(true)
        else
            self.heroEquipFreeTip:setVisible(false)
        end
    end

    if(self.heroFreeTip)then
        if heroVoApi:isHasFreeLottery()==true and playerVoApi:getPlayerLevel()>=20 then
            self.heroFreeTip:setVisible(true)
        else
            self.heroFreeTip:setVisible(false)
        end
    end
end

--点击tab页签 idx:索引
function heroTotalNewDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function heroTotalNewDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function heroTotalNewDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function heroTotalNewDialog:tick()
    if self and self.isShowTip~=heroVoApi:isHasFreeLottery() then
        if self.tv then
            self.tv:reloadData()
        end
        self.isShowTip=heroVoApi:isHasFreeLottery()
    else
        local heroTrialShowTip = false
        if base.heroTrial==1 and playerVoApi:getPlayerLevel()>=heroTrialVoApi:getLevelLimit() then
            local selectedTask = heroTrialVoApi:getSelectedTask()
            if selectedTask == nil or  heroTrialVoApi:checkIfCanGetReward() == true then
                heroTrialShowTip = true
            end
        end
        if self.tipForHeroTrial and self.tipForHeroTrial:isVisible() ~= heroTrialShowTip then
            self.tipForHeroTrial:setVisible(heroTrialShowTip)
        end

        local heroEquipLabShowTip = false
        if base.he==1 then
            local equipOpenLv=base.heroEquipOpenLv or 30
            if playerVoApi:getPlayerLevel()>= equipOpenLv and heroEquipVoApi:checkIfHasFreeLottery() == true then
            heroEquipLabShowTip = true
            end
        end
        if self.tipForHeroEquipLab and self.tipForHeroEquipLab:isVisible() ~= heroEquipLabShowTip then
            self.tipForHeroEquipLab:setVisible(heroEquipLabShowTip)
        end
    end
end

function heroTotalNewDialog:gotoCellByIdx(idx)
    if self.functionTb and self.functionTb[idx+1] and self.functionTb[idx+1].callBack then
        self.functionTb[idx+1].callBack()
    end
end

function heroTotalNewDialog:getIsShowTipIcon(heroVo)
    local isShow = false
    if heroEquipVoApi:checkIfCanUpOrJinjieByHid(heroVo.hid,heroVo.productOrder)==true or heroEquipVoApi:checkIfCanAwakenByHid(heroVo.hid,heroVo.productOrder)==true then
        isShow = true
    end

    return isShow
end

function heroTotalNewDialog:dispose()
    base.commonDialogOpened_WeakTb["heroTotalNewDialog"]=nil
    G_releaseHeroImage()
    self.expandIdx=nil
    self.isShowTip=false

    self.tipForHeroTrial = nil
    self.tipForHeroEquipLab = nil

    self=nil
    --CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/heroRecruitImage.plist")
    --CCTextureCache:sharedTextureCache():removeTextureForKey("public/heroRecruitImage.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/heroNew.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/heroNew.png")

        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")
end




