allShopSmalDiaChooseUsed=smallDialog:new()

function allShopSmalDiaChooseUsed:new(layerNum,getTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    nc.useDataTb = getTb
    nc.wholeBgSp=nil
    nc.dialogWidth=nil
    nc.dialogHeight=nil
    nc.isTouch=nil
    nc.bgLayer=nil
    nc.bgSize=nil
    nc.dialogLayer=nil

    return nc
end

function allShopSmalDiaChooseUsed:init()
    base:addNeedRefresh(self)
    self.dialogWidth=540
    self.dialogHeight=400

    self.isTouch=nil
    local function nilFunc()
    end

    local titleStr =  (self.useDataTb and self.useDataTb["titleStr"]) and self.useDataTb["titleStr"] or getlocal("dialog_title_prompt")
    if self.useDataTb and self.useDataTb.subTitleTb then
        self.subTitleTb = self.useDataTb.subTitleTb
        if SizeOfTable(self.subTitleTb) == 1 then
            self.dialogHeight = 250
        end
        self.selectShopType = self.useDataTb.selectShopType
    end

    local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg17.png", CCRect(268, 50, 1, 1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    local blackBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(self.dialogWidth-4, self.dialogHeight-46 - 40))
    blackBg:ignoreAnchorPointForPosition(false)
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(ccp(self.dialogWidth/2, 20))
    dialogBg:addChild(blackBg)

    local titleLb=GetTTFLabel(titleStr,26)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    -- titleLb:setColor(ccc3(183,247,255))

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem=GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn=CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
    dialogBg:addChild(closeBtn)

    self.dialogLayer=CCLayer:create()
    self:show()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    if self.useDataTb then
        self:addObjDescAndBtn()
    end

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(0,0)
    return self.dialogLayer
end

function allShopSmalDiaChooseUsed:addObjDescAndBtn()
    local sDesNums = SizeOfTable(self.subTitleTb)
    local usePosyScale = {0.75,0.25}
    if self.useDataTb and self.useDataTb.selectShopType then
        sDesNums = self:specialHandle(self.useDataTb.selectShopType,sDesNums)
    end
    local function goToNewDiaCall(tag,obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print("tag====>>>>",tag)
        self:gotoNow(tag)
    end
    -- print("sDesNums=====>>>>",sDesNums,SizeOfTable(self.subTitleTb))
    for i=1,sDesNums do
        
        local bg = G_addSp(self.bgLayer,ccp(8,20 + (self.dialogHeight - 86) * usePosyScale[i]),"newUI_bkg18.png",{anchorCcp=ccp(0,0.5),childNum=0})

        local gotoPic = G_addSp(self.bgLayer,ccp(70,20 + (self.dialogHeight - 86) * usePosyScale[i]),"newUI_gotoPic.png",{anchorCcp=ccp(0.5,0.5)})

        local gotoStr = GetTTFLabelWrap(self.subTitleTb[i],24,CCSizeMake(self.dialogWidth - 160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        gotoStr:setAnchorPoint(ccp(0,0.5))
        self.bgLayer:addChild(gotoStr)

        local gotoMenu = GetButtonItem("newUI_goto.png","newUI_goto.png","newUI_goto.png",goToNewDiaCall,i,"",33)
        -- gotoMenu:setScale(0.7)
        gotoMenu:setAnchorPoint(ccp(1,0.5))
        gotBtn=CCMenu:createWithItem(gotoMenu);
        gotBtn:setTouchPriority(-(self.layerNum-1)*20-3);
        self.bgLayer:addChild(gotBtn)

        if sDesNums == 1 then
            gotoStr:setPosition(ccp(140,20 + (self.dialogHeight - 86) * 0.5))
            bg:setPosition(8,20 + (self.dialogHeight - 86) * 0.5)
            gotoPic:setPosition(70,20 + (self.dialogHeight - 86) * 0.5)
        else
            gotoStr:setPosition(ccp(140,20 + (self.dialogHeight - 86) * usePosyScale[i]))
            bg:setPosition(8,20 + (self.dialogHeight - 86) * usePosyScale[i])
            gotoPic:setPosition(70,20 + (self.dialogHeight - 86) * usePosyScale[i])
        end
        gotBtn:setPosition(ccp(self.dialogWidth - 30,gotoStr:getPositionY()))
        
    end

    if sDesNums == 2 then
        local lineSp = CCSprite:createWithSpriteFrameName("aD_line.png")
        lineSp:setScaleX((self.dialogWidth - 40)/lineSp:getContentSize().width)
        lineSp:setPosition(ccp(self.bgLayer:getContentSize().width * 0.5,(self.dialogHeight - 66) * 0.5))
        self.bgLayer:addChild(lineSp)
    end
end
function allShopSmalDiaChooseUsed:specialHandle(selectShopType,oldNum)
    
    if selectShopType == "army" then
        if base.allianceWar2Switch == 0 and base.isAllianceWarSwitch == 0 then
            return 1
        end
        return oldNum
    else
        return oldNum
    end
end

function allShopSmalDiaChooseUsed:gotoNow(btnNum)
    local selectShopType = self.useDataTb.selectShopType or ""
    local useBtnNum = btnNum
    if self:isCanGo(selectShopType,btnNum) == false  then
        do return end
    end
    G_closeAllCommonDialog()

    if selectShopType =="feat" then
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
    end
    if selectShopType == "army" then
        if self.useDataTb.subTab and self.useDataTb.subTab == 3 then
            allShopVoApi:removeSelfAllDia()
            self:close()--小板子
            
            G_goToDialog("pp")
            local areaX,areaY = allianceDomainVoApi:getAreaPos()
            local areaStatus = allianceDomainVoApi:getAreaStatus()
            if areaX and areaY and areaStatus == 1 then
                if worldScene then
                    worldScene:focus(areaX,areaY,true)
                end
            end
        else
            if btnNum == 1 then--军团科技
                    local function realInit()
                        allShopVoApi:removeSelfAllDia()
                        self:close()--小板子

                        if base.isAllianceSwitch==0 then
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_willOpen"),nil,5)
                            do return end
                        end 
                        if allianceVoApi:isHasAlliance()==false then
                            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
                            local td=allianceDialog:new(1,3)
                            G_AllianceDialogTb[1]=td
                            local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
                            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
                            sceneGame:addChild(dialog,3)
                        else
                            allianceEventVoApi:clear()
                            local td,tbArr
                            if base.allianceNew == 1 then
                              require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
                              tbArr = {}
                              td=allianceExistDialogNew:new(3)
                            else
                              require "luascript/script/game/scene/gamedialog/allianceDialog/allianceExistDialog"                              
                              tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
                              td=allianceExistDialog:new(1,3)
                            end
                            
                            G_AllianceDialogTb[1]=td
                            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
                            sceneGame:addChild(dialog,3)

                            G_goAllianceFunctionDialog("alliance_technology",3 + 1)
                        end
                    end
                    local delay = CCDelayTime:create(0.4)
                    local fc= CCCallFunc:create(realInit)
                    local acArr=CCArray:create()
                    acArr:addObject(delay)
                    acArr:addObject(fc)
                    local seq=CCSequence:create(acArr)
                    self.dialogLayer:runAction(seq)
            else--军团战

                local function realInit()
                    allShopVoApi:removeSelfAllDia()
                    self:close()--小板子
                    local layerNum = 3
                    require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
                    local td=arenaTotalDialog:new(layerNum,true)
                    local tbArr={}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,layerNum)
                    sceneGame:addChild(dialog,layerNum)

                    if base.allianceWar2Switch <= 0 and base.isAllianceWarSwitch == 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4012"),30)
                    else
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if(selfAlliance==nil or selfAlliance.aid<=0)then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_errorNeedAlliance"),30)
                        else
                            layerNum = layerNum + 1
                            if base.allianceWar2Switch > 0 then--新版
                                local td=allianceWar2OverviewDialog:new(layerNum)
                                local tbArr={}
                                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_war"),true,layerNum)
                                sceneGame:addChild(dialog,layerNum)
                            elseif base.isAllianceWarSwitch == 1 then
                                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar/allianceWarOverviewDialog"
                                local td=allianceWarOverviewDialog:new(layerNum)
                                local tbArr={}
                                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_war"),false,layerNum)
                                sceneGame:addChild(dialog,layerNum)
                            end
                        end
                    end
                end
                local delay = CCDelayTime:create(0.4)
                local fc= CCCallFunc:create(realInit)
                local acArr=CCArray:create()
                acArr:addObject(delay)
                acArr:addObject(fc)
                local seq=CCSequence:create(acArr)
                self.dialogLayer:runAction(seq)
            end
        end
    elseif selectShopType == "drill" then--演习
            local function realInit()
                allShopVoApi:removeSelfAllDia()
                self:close()--小板子

                require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
                local td=arenaTotalDialog:new(3,true)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
                sceneGame:addChild(dialog,3)

                G_openArenaDialog(4)
            end
            
            local delay = CCDelayTime:create(0.4)
            local fc= CCCallFunc:create(realInit)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(fc)
            local seq=CCSequence:create(acArr)
            self.dialogLayer:runAction(seq)

    elseif selectShopType =="expe" then--远征
            local function realInit()
                allShopVoApi:removeSelfAllDia()
                self:close()--小板子
                return G_goToDialog("eb",4)
            end
            local delay = CCDelayTime:create(0.4)
            local fc= CCCallFunc:create(realInit)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(fc)
           local seq=CCSequence:create(acArr)
           self.dialogLayer:runAction(seq)
    elseif selectShopType == "diff" then--异元
            local function realInit()
                allShopVoApi:removeSelfAllDia()
                self:close()--小板子

                require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
                local td=arenaTotalDialog:new(3,true)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
                sceneGame:addChild(dialog,3)

                require "luascript/script/game/scene/gamedialog/dimensionalWar/dimensionalWarDialog"
                local td=dimensionalWarDialog:new()
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("dimensionalWar_title"),true,4)
                sceneGame:addChild(dialog,4)

            end
            local delay = CCDelayTime:create(0.4)
            local fc= CCCallFunc:create(realInit)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(fc)
            local seq=CCSequence:create(acArr)
            self.dialogLayer:runAction(seq)
    elseif selectShopType == "seiko" then--精工
            local function realInit()
                allShopVoApi:removeSelfAllDia()
                self:close()--小板子

                require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
                local td=heroTotalDialog:new(3,true)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
                sceneGame:addChild(dialog,3)

                require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipLabDialog" 
                local td=heroEquipLabDialog:new(false)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("equip_lab_title"),true,4)
                sceneGame:addChild(dialog,4)
            end

            local delay = CCDelayTime:create(0.4)
            local fc= CCCallFunc:create(realInit)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(fc)
            local seq=CCSequence:create(acArr)
            self.dialogLayer:runAction(seq)
    elseif selectShopType =="feat" then--军功
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
        mainUI:changeToWorld()
    elseif selectShopType == "race" then--夺海奇兵
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
        killRaceVoApi:showKillRaceDialog(self.layerNum+1)
    elseif selectShopType == "alien" then--异星科技
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子

        require "luascript/script/game/scene/gamedialog/alienTechDialog/alienCenterDialog"
        local td = alienCenterDialog:new()
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("sample_build_name_11"),true,3)
        sceneGame:addChild(vd,3)

        require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialog"
        local td2 = alienTechDialog:new(3,false,td)
        local tbArr={} --{getlocal("alien_tech_sub_title1"),getlocal("alien_tech_sub_title2"),getlocal("alien_tech_sub_title3")}
        local vd2 = td2:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_sub_title3"),true,4)
        sceneGame:addChild(vd2,4)
    elseif selectShopType == "stone" then--异星宝石
    
    elseif selectShopType == "accessory" then--配件
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子

        accessoryVoApi:showAccessoryDialog(sceneGame,3)
        accessoryVoApi:showBagDialog(4)  
    elseif selectShopType == "tender" then-- 超时空补给舰
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
        G_closeAllCommonDialog()
        tenderVoApi:showPropDialog(4,1)
    elseif selectShopType == "bestMixer" then-- 极品融合器
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
        G_closeAllCommonDialog()
        bestMixerVoApi:showEnterDialog(3)
    elseif selectShopType == "champion" then
        allShopVoApi:removeSelfAllDia()
        self:close()--小板子
        G_closeAllCommonDialog()
        require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
        local td=arenaTotalDialog:new(3,true)
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
        sceneGame:addChild(dialog,3)

        championshipWarVoApi:showMainDialog(4)
    else
        print("error~~~~~~~~~~~~~~selectShopType=====>>>>",selectShopType)
    end
        
end

function allShopSmalDiaChooseUsed:isCanGo(selectKey,useNum)--商店跳转功能 等级限制提示
    local curLv = playerVoApi:getPlayerLevel()--needRoleLevel
    local NeedTipLv = 0
    if selectKey == "army" then
        if useNum == 1 and curLv < 5 then
            NeedTipLv = 5
        elseif useNum == 2 then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if(selfAlliance==nil or selfAlliance.aid<=0)then
                  smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_errorNeedAlliance"),30)
                 return false
            end
        end
    elseif selectKey == "drill" and curLv < 10 then
        NeedTipLv = 10
    elseif selectKey == "expe" and curLv < 25 then
        NeedTipLv = 25
    elseif selectKey == "diff" and curLv < 30 then
        NeedTipLv = 30
    elseif selectKey == "seiko" and curLv < 30 then
        NeedTipLv = 30
    elseif selectKey == "feat" and rpShopVoApi:checkShopOpen() == false then -- 军功不到开放时间
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("not_to_time"),30)
        return false
    elseif selectKey == "race" then
        if base.killRaceSwitch==1 and killRaceVoApi:isShowKillRace()==true then
            -- 赛季
            local season = killRaceVoApi:getSeason()
            if season>0 then
                -- 等级不足
                if playerVoApi:getPlayerLevel()<killRaceVoApi:getPermitLevel() then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{killRaceVoApi:getPermitLevel()}),30)
                    return false
                end
                -- 状态，数据维护倒计时
                local status,cdTime = killRaceVoApi:getSeasonStatus()
                -- 数据维护期,不能进入
                if status==3 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_clear_data_stauts_prompt",{GetTimeStrForFleetSlot(cdTime)}),30)
                    return false
                end
                return true
            end
        end
        return false
    elseif selectKey == "alien" then
        if base.alien==0 or base.richMineOpen==0 then
            return false
        end
        if curLv<alienTechCfg.openlevel then
            NeedTipLv = alienTechCfg.openlevel
        end
    elseif selectKey == "stone" then

    elseif selectKey == "accessory" then
        if base.ifAccessoryOpen ==0 then
            return false
        end
        if curLv < 8 then
            NeedTipLv = 8
        end
    end

    if NeedTipLv > 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("needRoleLevel",{NeedTipLv}),30)
        return false
    end
    return true
end
function allShopSmalDiaChooseUsed:dispose()
    self.id = nil
    self.checkSp = nil
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.awardBtn = nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    self.dialogLayer=nil
    self.timeLb = nil
end


function allShopSmalDiaChooseUsed:close()
    self.awardBtn = nil
    self.timeLb = nil
    self.checkSp = nil
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    if self and self.dialogLayer then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end
    base:removeFromNeedRefresh(self)
end