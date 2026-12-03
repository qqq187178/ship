tankInfoDialog={}
function tankInfoDialog:new()
    local nc={
            bgLayer,
            touchDialogBg,
            isUseAmi,
            require4={}, --4个需求
            id,

            attLbAdd,
            lifeLbAdd,
            penetrateLb,
            armorLb,

            accurateLbAdd,
            criticalLbAdd,
            avoidLbAdd,
            decriticalLbAdd,

            critDmgLb,
            decritDmgLb,

          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end
--container:父容器 category:build,skill等 id:ID type:type isAmata:阿玛塔坦克播放战斗动画按钮
-- battleCallback 播放战斗动画  (isAmata,battleCallback  要同时传值  除了一开始写的isAmata)
function tankInfoDialog:create(container,id,layerNum,hideNum,isAmata,battleCallback)
    self.id=id
    self.isUseAmi=true

    self.plistTb = nil

    local function realInit()
        local td=self:new()
        td:init(container,id,layerNum,hideNum,isAmata,battleCallback)
    end

    local function onGetWarTale() -- 战争传记的数据
        if warTaleVoApi:isOpen() == true then
            warTaleVoApi:refreshData(realInit)
        else
            realInit()
        end
    end

    local function initMedal()
        if medalVoApi:isOpenMedal() == 1 and medalVoApi:checkIfHadData() == false then
            medalVoApi:getInitData(onGetWarTale,onGetWarTale)
        else
            onGetWarTale()
        end
    end

    local function initInfo()
        if base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true then
            accessoryVoApi:refreshData(initMedal)
        else
            initMedal()
        end
    end
    local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
    --异星科技增加技能点数
    if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getTechData and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
        alienTechVoApi:getTechData(initInfo)
    else
        initInfo()
    end   
end


function tankInfoDialog:init(parent,id,layerNum,hideNum,isAmata,battleCallback)

    if newGuidMgr:isNewGuiding()==true then
        do
            return
        end
    end
    
    local function touchDialog()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    
    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)

    local cellWidth=530
    local bgHeight=650--710--600
    if G_getCurChoseLanguage()~="cn" then
        bgHeight = 690--750
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    if base.ifAccessoryOpen==1 then
        bgHeight=bgHeight+70
    end
    local tvHeight=bgHeight-60


    local lbSize = CCSize(450, 0);
    
    -- if G_isIOS()==false then
    --     lbSize = CCSize(450, 0);
    -- end
    local textSizeD  --面板文字描述size
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
        textSizeD=23
    elseif G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" then
        textSizeD = 20
    else
        textSizeD=25
    end

    local skillHeight=0
    local isHasAbility=false
    local abilityID=tankCfg[id].abilityID
    local abilityLv=tankCfg[id].abilityLv
    local skillName=""
    local skillDesc=""
    local skillIcon=nil

    local addH=0
    --异星科技增加技能点数
    if base.alien==1 and base.richMineOpen==1 then
        if alienTechVoApi.getAlienAddSkill then
            local abilityIDAlien,abilityLvAlienAdd=alienTechVoApi:getAlienAddSkill(id)
            if abilityID==nil or abilityID=="" then
                if abilityIDAlien and abilityIDAlien~="" then
                    abilityID=abilityIDAlien
                end
            end
            if abilityLvAlienAdd and abilityLvAlienAdd>0 then
                abilityLv=abilityLvAlienAdd
            end
        end
        -- bgHeight=bgHeight+70
        -- tvHeight=tvHeight+70
        addH=addH+70
    end
    if abilityID and abilityID~="" and tonumber(abilityLv) and tonumber(abilityLv)>0 then
        abilityLv=tonumber(abilityLv)

        -- 天梯科技增加的技能等级
        local ghBuffTb, skillBuffTb = warTechVoApi:getBuffTb_gh()
        if skillBuffTb and next(skillBuffTb) ~= nil then
            local buffKey = "sk_"..abilityID.."_a"..id
            local addLv = 0
            if skillBuffTb[buffKey] then
                addLv = skillBuffTb[buffKey].addSkillLv
            end
            abilityLv = abilityLv + addLv
        end

        require "luascript/script/config/gameconfig/abilityCfg"
        local aCfg=abilityCfg[abilityID][abilityLv]
        skillName=getlocal(aCfg.name)
        local descParm={}
        if aCfg.value1 then
            table.insert(descParm,aCfg.value1*100)
        end
        if aCfg.value2 then
            local attValue = aCfg.value2*100
            if abilityID == "q" then
                attValue = aCfg.value2
            end
            table.insert(descParm, attValue)
        end
        if aCfg.value3 then
            table.insert(descParm,aCfg.value3*100)
        end
        skillDesc=getlocal(aCfg.desc,descParm)
        skillIcon=CCSprite:createWithSpriteFrameName(aCfg.icon)

        local skillDescLb1=GetTTFLabelWrap(skillDesc,textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        skillHeight=90+skillDescLb1:getContentSize().height

        isHasAbility=true
        -- bgHeight=bgHeight+skillHeight
        -- tvHeight=tvHeight+skillHeight
    end

    
    -- bgHeight=bgHeight-100
    -- tvHeight=tvHeight-100
    
    if tankCfg[id].tankAgainst and type(tankCfg[id].tankAgainst)=="table" and SizeOfTable(tankCfg[id].tankAgainst)~=0 then
        local type=tankCfg[id].tankAgainst[1]
        local kzDesLb = GetTTFLabelWrap(tankVoApi:getTankAgainstValueStr(type,tankCfg[id].tankAgainst[2]),textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local lbHeight = kzDesLb:getContentSize().height
        bgHeight=bgHeight+lbHeight+5+50
        tvHeight=tvHeight+lbHeight+5+50
    end

    if tankCfg[id].tankAgainst1 and type(tankCfg[id].tankAgainst1)=="table" and SizeOfTable(tankCfg[id].tankAgainst1)~=0 then
        for k,v in pairs(tankCfg[id].tankAgainst1) do
            if v and type(v)=="table" then
                if v[1] and v[2] then
                    local type=v[1]
                    local kzDesLb = GetTTFLabelWrap(tankVoApi:getTankAgainstValueStr(type,v[2]),textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    local lbHeight = kzDesLb:getContentSize().height
                    bgHeight=bgHeight+lbHeight+5+50
                    tvHeight=tvHeight+lbHeight+5+50
                end
            end
        end
        
    end
    if tankCfg[id].buffShow and type(tankCfg[id].buffShow)=="table" then
        local type=tankCfg[id].buffShow[1]

        local value
        if tonumber(tankCfg[id].buffvalue)<1 then
            value=tonumber(tankCfg[id].buffvalue)*100
        else
            value=tonumber(tankCfg[id].buffvalue)
        end
        local desStr=getlocal("tank_gh_des_" .. type,{value})
        -- local ghDesLb,lbHeight=G_getRichTextLabel(desStr,{G_ColorWhite,G_ColorGreen},labelSize-2,lbSize.width,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local ghDesLb = GetTTFLabelWrap(desStr,textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local lbHeight = ghDesLb:getContentSize().height
        -- local desH=ghDesLb:getContentSize().height
        bgHeight=bgHeight+lbHeight+5+50
        tvHeight=tvHeight+lbHeight+5+50
        -- addH = addH+lbHeight+5+50
    end

    if bgHeight > G_VisibleSizeHeight then
        bgHeight = G_VisibleSizeHeight
    end
    
    dialogBg:setContentSize(CCSizeMake(cellWidth,bgHeight))
    self.bgLayer=dialogBg

    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);



    local cellHeight=tvHeight+addH+skillHeight
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            self.container=cell
            
            local dialogBgHeight=cellHeight+20
            -- 舰队背景
            local spriteIconBg = CCSprite:createWithSpriteFrameName("info_ship_bg.jpg")
            spriteIconBg:setScale(cellWidth/spriteIconBg:getContentSize().width)
            spriteIconBg:setOpacity(80)
            spriteIconBg:setAnchorPoint(ccp(0.5,1))
            spriteIconBg:setPosition(ccp(cellWidth/2,dialogBgHeight-20))
            self.container:addChild(spriteIconBg,1)
            -- 舰队
            local spriteIcon
            spriteIcon,self.plistTb,self.effectPlist = tankVoApi:getFleetPicSp(id,function()end,3,true)
            spriteIcon:setAnchorPoint(ccp(0.5,0.5))
            spriteIcon:setPosition(ccp(cellWidth/2,dialogBgHeight-spriteIconBg:getContentSize().height*0.67))
            self.container:addChild(spriteIcon,2)

            if eliteShipVoApi:isOpen()==true then
                local skillBgPic,skillIconPic,eliteSkillStr,skillStrColor,equipSkillFlag = eliteShipVoApi:getFleetSkillSmallIconInfo("a"..id)
                if equipSkillFlag==1 then

                    local starSp = tolua.cast(spriteIcon:getChildByTag(521),"CCSprite")

                    local eliteSkillLb = GetTTFLabelWrap(eliteSkillStr,G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
                    eliteSkillLb:setAnchorPoint(ccp(1,0))
                    eliteSkillLb:setPosition(spriteIcon:getContentSize().width/2+241,starSp:getPositionY()+20)
                    eliteSkillLb:setColor(skillStrColor)
                    spriteIcon:addChild(eliteSkillLb)

                    -- 显示当前战舰装备的精锐技能
                    local eliteSkillBg = CCSprite:createWithSpriteFrameName(skillBgPic)
                    eliteSkillBg:setAnchorPoint(ccp(1,0))
                    eliteSkillBg:setPosition(eliteSkillLb:getPositionX(),eliteSkillLb:getPositionY()+eliteSkillLb:getContentSize().height+5)
                    spriteIcon:addChild(eliteSkillBg)

                    if skillIconPic then
                        local eliteSkillIcon = CCSprite:createWithSpriteFrameName(skillIconPic)
                        eliteSkillIcon:setPosition(getCenterPoint(eliteSkillBg))
                        eliteSkillIcon:setScale((eliteSkillBg:getContentSize().height)/eliteSkillIcon:getContentSize().height)
                        eliteSkillBg:addChild(eliteSkillIcon)
                    end
                end
            end
            

            local lbName=GetTTFLabelWrap(getlocal(tankCfg[id].name),26,CCSizeMake(cellWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
           lbName:setPosition(30,dialogBgHeight-20)
           lbName:setAnchorPoint(ccp(0,1));
           self.container:addChild(lbName,2)
           
            if hideNum == false or hideNum == nil then
               local lbNum=GetTTFLabel(getlocal("schedule_ship_num",{tankVoApi:getTankCountByItemId(id)}),24)
               lbNum:setPosition(30,dialogBgHeight-60)
               lbNum:setAnchorPoint(ccp(0,1));
               self.container:addChild(lbNum,2)
            end

            -- local yDiff = 340
            -- if G_getCurChoseLanguage()~="cn" then
            --     yDiff = 360
            -- end
            -- local lbDescription=GetTTFLabelWrap(getlocal(tankCfg[id].description),textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            -- lbDescription:setPosition(40,dialogBgHeight-yDiff)
            -- lbDescription:setAnchorPoint(ccp(0,0.5))
            -- self.container:addChild(lbDescription,2)

            -- 阿玛塔播放动画
            if isAmata then
                local function touchAction(tag,object )
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        self.actionTouchFir:setEnabled(false)
                        PlayEffect(audioCfg.mouseClick)
                        self:close()
                        if battleCallback then
                            battleCallback()
                        end
                        
                    end
                    
                end 
                self.actionTouchFir = GetButtonItem("cameraButton.png","cameraButton_down.png","cameraButton.png",touchAction,nil,nil,0)
                self.actionTouchFir:setAnchorPoint(ccp(0.5,0))
                local actionTouchFirMenu = CCMenu:createWithItem(self.actionTouchFir)
                actionTouchFirMenu:setTouchPriority(-(layerNum-1)*20-2)
                actionTouchFirMenu:setPosition(ccp(cellWidth-70,dialogBgHeight-285))
                self.container:addChild(actionTouchFirMenu)

            end


            local firstSpX = 50-10
            local firstLbX = 110-10
            
            local secndSpX = 230+30
            local secndLbX = 290+30

            local labelSize = 18
            local labelWidth = 150
            
            if G_getCurChoseLanguage()~="cn" then
                dialogBgHeight = dialogBgHeight - 90--150
            else
                dialogBgHeight = dialogBgHeight - 50--110
            end
            local kzH=dialogBgHeight - 290
            -- dialogBgHeight=dialogBgHeight+120
            if tankCfg[id].tankAgainst and type(tankCfg[id].tankAgainst)=="table" and SizeOfTable(tankCfg[id].tankAgainst)~=0 then
                local type=tankCfg[id].tankAgainst[1]

                local kzPic="tank_kz_" ..type.. ".png"
                local kzSp = CCSprite:createWithSpriteFrameName(kzPic);
                local iconScale= 50/kzSp:getContentSize().width
                kzSp:setAnchorPoint(ccp(0,0.5));
                kzSp:setPosition(firstSpX,kzH)
                self.container:addChild(kzSp,2)
                kzSp:setScale(iconScale)

                local nameStr=getlocal("tank_kz_name_" .. type)
                local kzNameLb=GetTTFLabel(nameStr,20)
                kzNameLb:setAnchorPoint(ccp(0,0.5))
                kzNameLb:setPosition(ccp(firstLbX,kzH))
                self.container:addChild(kzNameLb)

                local kzDesLb = GetTTFLabelWrap(tankVoApi:getTankAgainstValueStr(type,tankCfg[id].tankAgainst[2]),textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local lbHeight = kzDesLb:getContentSize().height
                kzDesLb:setPosition(firstSpX,kzH-30)
                kzDesLb:setAnchorPoint(ccp(0,1))
                self.container:addChild(kzDesLb,2)

                -- local desH=kzDesLb:getContentSize().height
                kzH=kzH-50-lbHeight-5

                dialogBgHeight=dialogBgHeight-lbHeight-50-5
            end
            if tankCfg[id].tankAgainst1 and type(tankCfg[id].tankAgainst1)=="table" and SizeOfTable(tankCfg[id].tankAgainst1)~=0 then
                for k,v in pairs(tankCfg[id].tankAgainst1) do
                    if v and type(v)=="table" then
                        if v[1] and v[2] then
                            local type=v[1]
                            local kzPic="tank_kz_" ..type.. ".png"
                            local kzSp = CCSprite:createWithSpriteFrameName(kzPic);
                            local iconScale= 50/kzSp:getContentSize().width
                            kzSp:setAnchorPoint(ccp(0,0.5));
                            kzSp:setPosition(firstSpX,kzH)
                            self.container:addChild(kzSp,2)
                            kzSp:setScale(iconScale)

                            local nameStr=getlocal("tank_kz_name_" .. type)
                            local kzNameLb=GetTTFLabel(nameStr,20)
                            kzNameLb:setAnchorPoint(ccp(0,0.5))
                            kzNameLb:setPosition(ccp(firstLbX,kzH))
                            self.container:addChild(kzNameLb)

                            local kzDesLb = GetTTFLabelWrap(tankVoApi:getTankAgainstValueStr(type,v[2]),textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            local lbHeight = kzDesLb:getContentSize().height
                            kzDesLb:setPosition(firstSpX,kzH-30)
                            kzDesLb:setAnchorPoint(ccp(0,1))
                            self.container:addChild(kzDesLb,2)

                            -- local desH=kzDesLb:getContentSize().height
                            kzH=kzH-50-lbHeight-5

                            dialogBgHeight=dialogBgHeight-lbHeight-50-5
                        end
                    end
                end
                
            end
            if tankCfg[id].buffShow and type(tankCfg[id].buffShow)=="table" then
                local type=tankCfg[id].buffShow[1]

                local ghPic="tank_gh_" ..type.. ".png"
                local ghSp = CCSprite:createWithSpriteFrameName(ghPic);
                local iconScale= 50/ghSp:getContentSize().width
                ghSp:setAnchorPoint(ccp(0,0.5));
                ghSp:setPosition(firstSpX,kzH)
                self.container:addChild(ghSp,2)
                ghSp:setScale(iconScale)

                local nameStr=getlocal("tank_gh_name_" .. type)
                local ghNameLb=GetTTFLabel(nameStr,20)
                ghNameLb:setAnchorPoint(ccp(0,0.5))
                ghNameLb:setPosition(ccp(firstLbX,kzH))
                self.container:addChild(ghNameLb)

                -- 天梯科技的光环属性加成
                local ghBuffTb = warTechVoApi:getBuffTb_gh() -- 天梯科技携带的光环buff
                local lvAdd = 0
                local value = tonumber(tankCfg[id].buffvalue)
                local value2 = tonumber(tankCfg[id].buffvalue2)

                if ghBuffTb and next(ghBuffTb) ~= nil then
                    local buffKey = "g_"..type.."_a"..id
                    if ghBuffTb[buffKey] then
                        value = value + ghBuffTb[buffKey].addV
                        if value2 and ghBuffTb[buffKey].addV2 then
                            value2 = value2 + ghBuffTb[buffKey].addV2
                        end

                        lvAdd = ghBuffTb[buffKey].addLv
                    end
                end

                local ghLvLb=GetTTFLabel(getlocal("fightLevel",{tankCfg[id].buffShow[2]+lvAdd}),20)
                ghLvLb:setAnchorPoint(ccp(0,0.5))
                ghLvLb:setPosition(ccp(firstLbX+ghNameLb:getContentSize().width+25,kzH))
                self.container:addChild(ghLvLb)
                ghLvLb:setColor(G_ColorYellowPro)

                value = eliteShipVoApi:getFleetRingSkillValueForInfo(id,value)
                value2 = eliteShipVoApi:getFleetRingSkillValueForInfo(id,value2)
                -- 判断补给舰科技第三条解锁状态,此加成值不可超过100%，否则显示有问题
                if tenderTechVoApi:checkOpen() and tenderTechVoApi:getAllTechLv() >= 3 then
                    value = value + value * tenderTechVoApi.techCfg.buffList[3].value
                    if value2 then
                        value2 = value2 + value2 * tenderTechVoApi.techCfg.buffList[3].value
                    end
                end
                if value<1 then
                    value=value*100
                end
                if value2 and value2<1 then
                    value2=value2*100
                end
                local desStr=getlocal("tank_gh_des_" .. type,{value, value2})
                -- local ghDesLb,lbHeight=G_getRichTextLabel(desStr,{G_ColorWhite,G_ColorGreen},labelSize-2,lbSize.width,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local ghDesLb = GetTTFLabelWrap(desStr,textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local lbHeight = ghDesLb:getContentSize().height
                ghDesLb:setPosition(firstSpX,kzH-30)
                ghDesLb:setAnchorPoint(ccp(0,1))
                self.container:addChild(ghDesLb,2)


                -- local desH=ghDesLb:getContentSize().height
                dialogBgHeight=dialogBgHeight-lbHeight-50-5
            end
            -- dialogBgHeight=dialogBgHeight-10

            if isHasAbility==true and skillIcon then
                local lineSp3 = CCSprite:createWithSpriteFrameName("LineEntity.png");
                lineSp3:setAnchorPoint(ccp(0.5,0.5));
                lineSp3:setPosition(cellWidth/2,dialogBgHeight-275)
                self.container:addChild(lineSp3,2)
                lineSp3:setScaleX((cellWidth-50)/lineSp3:getContentSize().width)
                lineSp3:setScaleY(2)

                skillIcon:setAnchorPoint(ccp(0,0.5));
                skillIcon:setPosition(firstSpX,dialogBgHeight-315)
                self.container:addChild(skillIcon,2)
                skillIcon:setScale(50/skillIcon:getContentSize().width)

                local skillNameLb=GetTTFLabel(skillName,20)
                skillNameLb:setAnchorPoint(ccp(0,0.5))
                skillNameLb:setPosition(ccp(firstLbX,dialogBgHeight-315))
                self.container:addChild(skillNameLb)

                local skillLvLb=GetTTFLabel(getlocal("fightLevel",{abilityLv}),20)
                skillLvLb:setAnchorPoint(ccp(0,0.5))
                skillLvLb:setPosition(ccp(firstLbX+skillNameLb:getContentSize().width+25,dialogBgHeight-315))
                self.container:addChild(skillLvLb)
                skillLvLb:setColor(G_ColorYellowPro)

                local skillDescLb=GetTTFLabelWrap(skillDesc,textSizeD,lbSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                skillDescLb:setAnchorPoint(ccp(0,1))
                skillDescLb:setPosition(firstSpX,dialogBgHeight-350)
                self.container:addChild(skillDescLb,2)



                dialogBgHeight=dialogBgHeight-skillHeight
            end

            
            local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd=tankVoApi:getTankAddProperty(id);
            local baseAttack=tonumber(tankCfg[id].attack)+baseAttackAdd
            local baseLife=tonumber(tankCfg[id].life)+baseLifeAdd
            local carryResource=tonumber(tankCfg[id].carryResource)

        --攻击    
            local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png");
            local iconScale= 50/attackSp:getContentSize().width
            attackSp:setAnchorPoint(ccp(0,0.5));
            attackSp:setPosition(firstSpX,dialogBgHeight-320)
            self.container:addChild(attackSp,2)
            attackSp:setScale(iconScale)
            
            local attLb=GetTTFLabel(baseAttack,20)
            attLb:setAnchorPoint(ccp(0,0.5))
            attLb:setPosition(ccp(firstLbX,dialogBgHeight-320-14))
            self.container:addChild(attLb)
            
            self.attLbAdd=GetTTFLabel(G_checkPlusNum(attack),20)
            self.attLbAdd:setAnchorPoint(ccp(0,0.5))
            self.attLbAdd:setPosition(ccp(firstLbX+attLb:getContentSize().width,dialogBgHeight-320-14))
            self.attLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.attLbAdd)
            
            local attNameLb=GetTTFLabelWrap(getlocal("tankAtk"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            attNameLb:setAnchorPoint(ccp(0,0.5))
            attNameLb:setPosition(ccp(firstLbX,dialogBgHeight-320+14))
            self.container:addChild(attNameLb)
        --血量
            local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png");
            lifeSp:setAnchorPoint(ccp(0,0.5));
            lifeSp:setPosition(firstSpX,dialogBgHeight-390)
            self.container:addChild(lifeSp,2)
            lifeSp:setScale(iconScale)
            
            local lifeLb=GetTTFLabel(baseLife,20)
            lifeLb:setAnchorPoint(ccp(0,0.5))
            lifeLb:setPosition(ccp(firstLbX,dialogBgHeight-390-14))
            self.container:addChild(lifeLb)
            
            self.lifeLbAdd=GetTTFLabel(G_checkPlusNum(life),20)
            self.lifeLbAdd:setAnchorPoint(ccp(0,0.5))
            self.lifeLbAdd:setPosition(ccp(firstLbX+lifeLb:getContentSize().width,dialogBgHeight-390-14))
            self.lifeLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.lifeLbAdd)
            
            local lifeNameLb=GetTTFLabelWrap(getlocal("tankBlood"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lifeNameLb:setAnchorPoint(ccp(0,0.5))
            lifeNameLb:setPosition(ccp(firstLbX,dialogBgHeight-390+14))
            self.container:addChild(lifeNameLb)

        -- 载重 carryResource
            local carrySp = CCSprite:createWithSpriteFrameName("tank_carry_icon.png");
            carrySp:setAnchorPoint(ccp(0,0.5));
            carrySp:setPosition(secndSpX,dialogBgHeight-390)
            self.container:addChild(carrySp,2)
            carrySp:setScale(iconScale)
            
            local carryLb=GetTTFLabel(carryResource,20)
            carryLb:setAnchorPoint(ccp(0,0.5))
            carryLb:setPosition(ccp(secndLbX,dialogBgHeight-390-14))
            self.container:addChild(carryLb)
            
            local tankTb={{id,1}}
            local totalCarry=tankVoApi:getAttackTanksCarryResource(tankTb)
            self.carryAdd=GetTTFLabel(G_checkPlusNum(totalCarry-carryResource),20)
            self.carryAdd:setAnchorPoint(ccp(0,0.5))
            self.carryAdd:setPosition(ccp(secndLbX+carryLb:getContentSize().width,dialogBgHeight-390-14))
            self.carryAdd:setColor(G_ColorGreen)
            self.container:addChild(self.carryAdd)
            
            local carryNameLb=GetTTFLabelWrap(getlocal("sample_tech_name_24"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            carryNameLb:setAnchorPoint(ccp(0,0.5))
            carryNameLb:setPosition(ccp(secndLbX,dialogBgHeight-390+14))
            self.container:addChild(carryNameLb)
            

        --精准  （命中）
            local accurateSp = CCSprite:createWithSpriteFrameName("skill_01.png");
            accurateSp:setAnchorPoint(ccp(0,0.5));
            accurateSp:setPosition(firstSpX,dialogBgHeight-460)
            self.container:addChild(accurateSp,2)
            accurateSp:setScale(iconScale)
            
            local accurateLb=GetTTFLabel(tankCfg[id].accurate.."%",20)
            accurateLb:setAnchorPoint(ccp(0,0.5))
            accurateLb:setPosition(ccp(firstLbX,dialogBgHeight-474))
            self.container:addChild(accurateLb)
            
            self.accurateLbAdd=GetTTFLabel(G_checkPlusNum(accurate).."%",20)
            self.accurateLbAdd:setAnchorPoint(ccp(0,0.5))
            self.accurateLbAdd:setPosition(ccp(firstLbX+accurateLb:getContentSize().width,dialogBgHeight-474))
            self.accurateLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.accurateLbAdd)

            local accurateNameLb=GetTTFLabelWrap(getlocal("sample_skill_name_101"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            accurateNameLb:setAnchorPoint(ccp(0,0.5))
            accurateNameLb:setPosition(ccp(firstLbX,dialogBgHeight-446))
            self.container:addChild(accurateNameLb)

        --暴击    
            local criticalSp = CCSprite:createWithSpriteFrameName("skill_03.png");
            criticalSp:setAnchorPoint(ccp(0,0.5));
            criticalSp:setPosition(firstSpX,dialogBgHeight-530)
            self.container:addChild(criticalSp,2)
            criticalSp:setScale(iconScale)
            
            local criticalLb=GetTTFLabel(tankCfg[id].critical.."%",20)
            criticalLb:setAnchorPoint(ccp(0,0.5))
            criticalLb:setPosition(ccp(firstLbX,dialogBgHeight-530-14))
            self.container:addChild(criticalLb)
            
            self.criticalLbAdd=GetTTFLabel(G_checkPlusNum(critical).."%",20)
            self.criticalLbAdd:setAnchorPoint(ccp(0,0.5))
            self.criticalLbAdd:setPosition(ccp(firstLbX+criticalLb:getContentSize().width,dialogBgHeight-530-14))
            self.criticalLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.criticalLbAdd)
            
            local criticalNameLb=GetTTFLabelWrap(getlocal("sample_skill_name_103"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            criticalNameLb:setAnchorPoint(ccp(0,0.5))
            criticalNameLb:setPosition(ccp(firstLbX,dialogBgHeight-530+14))
            self.container:addChild(criticalNameLb)
            
        --闪避 （机动） 
            local avoidSp = CCSprite:createWithSpriteFrameName("skill_02.png");
            avoidSp:setAnchorPoint(ccp(0,0.5));
            avoidSp:setPosition(secndSpX,dialogBgHeight-460)
            self.container:addChild(avoidSp,2)
            avoidSp:setScale(iconScale)
            
            local avoidLb=GetTTFLabel(tankCfg[id].avoid.."%",20)
            avoidLb:setAnchorPoint(ccp(0,0.5))
            avoidLb:setPosition(ccp(secndLbX,dialogBgHeight-460-14))
            self.container:addChild(avoidLb)
            
            self.avoidLbAdd=GetTTFLabel(G_checkPlusNum(avoid).."%",20)
            self.avoidLbAdd:setAnchorPoint(ccp(0,0.5))
            self.avoidLbAdd:setPosition(ccp(secndLbX+avoidLb:getContentSize().width,dialogBgHeight-460-14))
            self.avoidLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.avoidLbAdd)
            
            local avoidNameLb=GetTTFLabelWrap(getlocal("sample_skill_name_102"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            avoidNameLb:setAnchorPoint(ccp(0,0.5))
            avoidNameLb:setPosition(ccp(secndLbX,dialogBgHeight-460+14))
            self.container:addChild(avoidNameLb)
            
        --坚韧 （装甲）
            local decriticalSp = CCSprite:createWithSpriteFrameName("skill_04.png");
            decriticalSp:setAnchorPoint(ccp(0,0.5));
            decriticalSp:setPosition(secndSpX,dialogBgHeight-530)
            self.container:addChild(decriticalSp,2)
            decriticalSp:setScale(iconScale)
            
            local decriticalLb=GetTTFLabel(tankCfg[id].decritical.."%",20)
            decriticalLb:setAnchorPoint(ccp(0,0.5))
            decriticalLb:setPosition(ccp(secndLbX,dialogBgHeight-530-14))
            self.container:addChild(decriticalLb)
            
            self.decriticalLbAdd=GetTTFLabel(G_checkPlusNum(decritical).."%",20)
            self.decriticalLbAdd:setAnchorPoint(ccp(0,0.5))
            self.decriticalLbAdd:setPosition(ccp(secndLbX+decriticalLb:getContentSize().width,dialogBgHeight-530-14))
            self.decriticalLbAdd:setColor(G_ColorGreen)
            self.container:addChild(self.decriticalLbAdd)
            
            local decriticalNameLb=GetTTFLabelWrap(getlocal("sample_skill_name_104"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            decriticalNameLb:setAnchorPoint(ccp(0,0.5))
            decriticalNameLb:setPosition(ccp(secndLbX,dialogBgHeight-530+14))
            self.container:addChild(decriticalNameLb)

        --配件开关
            if base.ifAccessoryOpen==1 then
                --击破  
                local penetrateSp = CCSprite:createWithSpriteFrameName("attributeARP.png");
                penetrateSp:setAnchorPoint(ccp(0,0.5));
                penetrateSp:setPosition(firstSpX,dialogBgHeight-600)
                self.container:addChild(penetrateSp,2)
                penetrateSp:setScale(iconScale)
                
                self.penetrateLb=GetTTFLabel(G_checkPlusNum(penetrate),20)
                self.penetrateLb:setAnchorPoint(ccp(0,0.5))
                self.penetrateLb:setPosition(ccp(firstLbX,dialogBgHeight-600-14))
                self.container:addChild(self.penetrateLb)
                self.penetrateLb:setColor(G_ColorGreen)

                local penetrateNameLb=GetTTFLabelWrap(getlocal("accessory_prop_name_1"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                penetrateNameLb:setAnchorPoint(ccp(0,0.5))
                penetrateNameLb:setPosition(ccp(firstLbX,dialogBgHeight-600+14))
                self.container:addChild(penetrateNameLb)

                --防护
                local armorSp = CCSprite:createWithSpriteFrameName("attributeArmor.png");
                armorSp:setAnchorPoint(ccp(0,0.5));
                armorSp:setPosition(secndSpX,dialogBgHeight-600)
                self.container:addChild(armorSp,2)
                armorSp:setScale(iconScale)
                
                self.armorLb=GetTTFLabel(G_checkPlusNum(armor),20)
                self.armorLb:setAnchorPoint(ccp(0,0.5))
                self.armorLb:setPosition(ccp(secndLbX,dialogBgHeight-600-14))
                self.container:addChild(self.armorLb)
                self.armorLb:setColor(G_ColorGreen)
                
                local armorNameLb=GetTTFLabelWrap(getlocal("accessory_prop_name_2"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                armorNameLb:setAnchorPoint(ccp(0,0.5))
                armorNameLb:setPosition(ccp(secndLbX,dialogBgHeight-600+14))
                self.container:addChild(armorNameLb)
            end

            --异星科技
            if base.alien==1 and base.richMineOpen==1 then
                --暴击伤害增加 （爆伤）
                local critDmgSp = CCSprite:createWithSpriteFrameName("skill_110.png");
                critDmgSp:setAnchorPoint(ccp(0,0.5));
                critDmgSp:setPosition(firstSpX,dialogBgHeight-600-70)
                self.container:addChild(critDmgSp,2)
                critDmgSp:setScale(iconScale)
                
                self.critDmgLb=GetTTFLabel(G_checkPlusNum(critDmg).."%",20)
                self.critDmgLb:setAnchorPoint(ccp(0,0.5))
                self.critDmgLb:setPosition(ccp(firstLbX,dialogBgHeight-600-14-70))
                self.container:addChild(self.critDmgLb)
                self.critDmgLb:setColor(G_ColorGreen)

                local critDmgNameLb=GetTTFLabelWrap(getlocal("property_critDmg"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                -- local critDmgNameLb=GetTTFLabelWrap("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                critDmgNameLb:setAnchorPoint(ccp(0,0.5))
                critDmgNameLb:setPosition(ccp(firstLbX,dialogBgHeight-600+14-70))
                self.container:addChild(critDmgNameLb)

                --暴击伤害减少（韧性）
                local decritDmgSp = CCSprite:createWithSpriteFrameName("skill_111.png");
                decritDmgSp:setAnchorPoint(ccp(0,0.5));
                decritDmgSp:setPosition(secndSpX,dialogBgHeight-600-70)
                self.container:addChild(decritDmgSp,2)
                decritDmgSp:setScale(iconScale)
                
                -- 检测补给舰科技buff解锁状态
                if tenderTechVoApi:checkOpen() and tenderTechVoApi:getAllTechLv() >= 1 then
                    decritDmg = decritDmg + tenderTechVoApi.techCfg.buffList[1].value *100
                end
                self.decritDmgLb=GetTTFLabel(G_checkPlusNum(decritDmg).."%",20)
                self.decritDmgLb:setAnchorPoint(ccp(0,0.5))
                self.decritDmgLb:setPosition(ccp(secndLbX,dialogBgHeight-600-14-70))
                self.container:addChild(self.decritDmgLb)
                self.decritDmgLb:setColor(G_ColorGreen)
                
                local decritDmgNameLb=GetTTFLabelWrap(getlocal("property_decritDmg"),labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                -- local decritDmgNameLb=GetTTFLabelWrap("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",labelSize,CCSizeMake(labelWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                decritDmgNameLb:setAnchorPoint(ccp(0,0.5))
                decritDmgNameLb:setPosition(ccp(secndLbX,dialogBgHeight-600+14-70))
                self.container:addChild(decritDmgNameLb)
            end

            -- 10008 ~ 10038这几种船显示击破、防护、爆伤、韧性的基础白字属性
            if id == 10008 or id == 10018 or id == 10028 or id == 10038 then
                local arpLb=GetTTFLabel(tankCfg[id].arp or 0,20) -- 击破
                arpLb:setAnchorPoint(ccp(0,0.5))
                arpLb:setPosition(ccp(firstLbX,dialogBgHeight-600-14))
                self.container:addChild(arpLb)
                self.penetrateLb:setPositionX(firstLbX+G_getW(arpLb))

                local defLb=GetTTFLabel(tankCfg[id].armor or 0,20) --防护
                defLb:setAnchorPoint(ccp(0,0.5))
                defLb:setPosition(ccp(secndLbX,dialogBgHeight-600-14))
                self.container:addChild(defLb)
                self.armorLb:setPositionX(secndLbX+G_getW(defLb))
                
                local critHurtLb=GetTTFLabel((tankCfg[id].critDmg or 0).."%",20) -- 爆伤
                critHurtLb:setAnchorPoint(ccp(0,0.5))
                critHurtLb:setPosition(ccp(firstLbX,dialogBgHeight-600-14-70))
                self.container:addChild(critHurtLb)
                self.critDmgLb:setPositionX(firstLbX+G_getW(critHurtLb))

                local deCritHurtLb=GetTTFLabel((tankCfg[id].decritDmg or 0).."%",20) -- 韧性
                deCritHurtLb:setAnchorPoint(ccp(0,0.5))
                deCritHurtLb:setPosition(ccp(secndLbX,dialogBgHeight-600-14-70))
                self.container:addChild(deCritHurtLb)
                self.decritDmgLb:setPositionX(secndLbX+G_getW(deCritHurtLb))
            end


            local typeStr = "pro_ship_attacktype_"..tankCfg[id].attackNum

            local attackTypeSp = CCSprite:createWithSpriteFrameName(typeStr..".png");
            attackTypeSp:setAnchorPoint(ccp(0,0.5));
            attackTypeSp:setPosition(secndSpX,dialogBgHeight-320)
            self.container:addChild(attackTypeSp,2)
            attackTypeSp:setScale(iconScale)
            
            -- if abilityCfg[tankCfg[id].abilityID]~=nil then
            --     local nameS=abilityCfg[tankCfg[id].abilityID][tonumber(tankCfg[id].abilityLv)].icon
            --     local attackTypeSp = CCSprite:createWithSpriteFrameName(nameS);
            --     attackTypeSp:setAnchorPoint(ccp(0,0.5));
            --     attackTypeSp:setPosition(secndSpX,dialogBgHeight-390)
            --     self.container:addChild(attackTypeSp,2)
            --     attackTypeSp:setScale(iconScale)
                
            --     local nameN=abilityCfg[tankCfg[id].abilityID][tonumber(tankCfg[id].abilityLv)].name
            --     local attackTypeLb=GetTTFLabelWrap(getlocal(nameN),20,CCSizeMake(24*8,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)--第二列第二行增加宽度限制
            --     attackTypeLb:setAnchorPoint(ccp(0,0.5))
            --     attackTypeLb:setPosition(ccp(secndLbX,dialogBgHeight-390))
            --     self.container:addChild(attackTypeLb)

            -- end
            

            local attTypeLb=GetTTFLabelWrap(getlocal(typeStr),20,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            attTypeLb:setAnchorPoint(ccp(0,0.5))
            attTypeLb:setPosition(ccp(secndLbX,dialogBgHeight-320))
            self.container:addChild(attTypeLb)

            
            local lineSp1 = CCSprite:createWithSpriteFrameName("LineEntity.png");
            lineSp1:setAnchorPoint(ccp(0.5,0.5));
            lineSp1:setPosition(cellWidth/2,dialogBgHeight-275)
            self.container:addChild(lineSp1,2)
            lineSp1:setScaleX((cellWidth-50)/lineSp1:getContentSize().width)
            lineSp1:setScaleY(2)
            
            local lineSp2 = CCSprite:createWithSpriteFrameName("LineEntity.png");
            lineSp2:setAnchorPoint(ccp(0.5,0.5));
            lineSp2:setPosition(cellWidth/2,dialogBgHeight-423)
            self.container:addChild(lineSp2,2)
            lineSp2:setScaleX((cellWidth-50)/lineSp2:getContentSize().width)
            lineSp2:setScaleY(2)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,bgHeight - 60),nil)--tvHeight
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,30))
    dialogBg:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    
    



    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.bgLayer,layerNum+1)
    self:show()

end
--显示面板,加效果
function tankInfoDialog:show()

    --if self.isUseAmi~=nil then
       local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
       local function callBack()
        
            if base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true then
                --没有装备数据
                local function onRequestEnd(fn,data)
                    if self==nil then
                        do
                            return
                        end
                    end
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.accessory then
                            accessoryVoApi:onRefreshData(sData.data.accessory)
                            if self and self.id then
                                local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd=tankVoApi:getTankAddProperty(self.id)
                                if self.attLbAdd then
                                    self.attLbAdd=tolua.cast(self.attLbAdd,"CCLabelTTF")
                                    if self.attLbAdd then
                                        self.attLbAdd:setString(G_checkPlusNum(attack))
                                    end
                                end
                                if self.lifeLbAdd then
                                    self.lifeLbAdd=tolua.cast(self.lifeLbAdd,"CCLabelTTF")
                                    if self.lifeLbAdd then
                                        self.lifeLbAdd:setString(G_checkPlusNum(life))
                                    end
                                end
                                if self.penetrateLb then
                                    self.penetrateLb=tolua.cast(self.penetrateLb,"CCLabelTTF")
                                    if self.penetrateLb then
                                        self.penetrateLb:setString(penetrate)
                                    end
                                end
                                if self.armorLb then
                                    self.armorLb=tolua.cast(self.armorLb,"CCLabelTTF")
                                    if self.armorLb then
                                        self.armorLb:setString(armor)
                                    end
                                end
                            end
                        end
                        self:updateAddAttNum()
                    end
                end
                socketHelper:getAllAccesory(onRequestEnd,false)
            else
                self:updateAddAttNum()
            end
            base:cancleWait()
       end
       local callFunc=CCCallFunc:create(callBack)
       
       local scaleTo1=CCScaleTo:create(0.1, 1.1);
       local scaleTo2=CCScaleTo:create(0.07, 1);

       local acArr=CCArray:create()
       acArr:addObject(scaleTo1)
       acArr:addObject(scaleTo2)
       acArr:addObject(callFunc)
        
       local seq=CCSequence:create(acArr)
       self.bgLayer:runAction(seq)
   --end
   
   
end


--关卡科技加成数据更新
function tankInfoDialog:updateAddAttNum()
    local techFlag=checkPointVoApi:getTechFlag()
    if techFlag==-1 then
        local function challengeRewardlistCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:refreshAddAttNum()
                checkPointVoApi:setTechFlag(1)
            end
        end
        socketHelper:challengeRewardlist(challengeRewardlistCallback)
    else
        self:refreshAddAttNum()
    end
end

--更新坦克属性加成
function tankInfoDialog:refreshAddAttNum()
    if self and self.id then
        local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd=tankVoApi:getTankAddProperty(self.id)
        if self.attLbAdd then
            self.attLbAdd=tolua.cast(self.attLbAdd,"CCLabelTTF")
            if self.attLbAdd then
                self.attLbAdd:setString(G_checkPlusNum(attack))
            end
        end
        if self.lifeLbAdd then
            self.lifeLbAdd=tolua.cast(self.lifeLbAdd,"CCLabelTTF")
            if self.lifeLbAdd then
                self.lifeLbAdd:setString(G_checkPlusNum(life))
            end
        end
        if self.accurateLbAdd then -- 命中
            self.accurateLbAdd=tolua.cast(self.accurateLbAdd,"CCLabelTTF")
            if self.accurateLbAdd then
                self.accurateLbAdd:setString(G_checkPlusNum(accurate).."%")
            end
        end
        if self.criticalLbAdd then -- 暴击
            self.criticalLbAdd=tolua.cast(self.criticalLbAdd,"CCLabelTTF")
            if self.criticalLbAdd then
                self.criticalLbAdd:setString(G_checkPlusNum(critical).."%")
            end
        end
        if self.avoidLbAdd then -- 机动
            self.avoidLbAdd=tolua.cast(self.avoidLbAdd,"CCLabelTTF")
            if self.avoidLbAdd then
                self.avoidLbAdd:setString(G_checkPlusNum(avoid).."%")
            end
        end
        if self.decriticalLbAdd then -- 韧性
            self.decriticalLbAdd=tolua.cast(self.decriticalLbAdd,"CCLabelTTF")
            if self.decriticalLbAdd then
                self.decriticalLbAdd:setString(G_checkPlusNum(decritical).."%")
            end
        end
        if self.penetrateLb then -- 击破
            self.penetrateLb=tolua.cast(self.penetrateLb,"CCLabelTTF")
            if self.penetrateLb then
                self.penetrateLb:setString(G_checkPlusNum(penetrate))
            end
        end
        if self.armorLb then -- 防护
            self.armorLb=tolua.cast(self.armorLb,"CCLabelTTF")
            if self.armorLb then
                self.armorLb:setString(G_checkPlusNum(armor))
            end
        end
    end
end



function tankInfoDialog:close()

    if self.isUseAmi~=nil then
    local function realClose()
    self.touchDialogBg:removeFromParentAndCleanup(true)
        return self:realClose()
    end
   local fc= CCCallFunc:create(realClose)
    local scaleTo1=CCScaleTo:create(0.1, 1.1);
   local scaleTo2=CCScaleTo:create(0.07, 0.8);

   local acArr=CCArray:create()
   acArr:addObject(scaleTo1)
   acArr:addObject(scaleTo2)
   acArr:addObject(fc)
    
   local seq=CCSequence:create(acArr)
   self.bgLayer:runAction(seq)
   else
        self:realClose()

   end
   
   
end
function tankInfoDialog:realClose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil

end
function tankInfoDialog:tick()

    
end

function tankInfoDialog:dispose() --释放方法

 self.touchDialogBg=nil
    self.bgLayer=nil
    for k,v in pairs(self.pp4) do
         k=nil
         v=nil
    end

    self.have4=nil
    self.id=nil
    self.attLbAdd=nil
    self.lifeLbAdd=nil
    self.penetrateLb=nil
    self.armorLb=nil
    self.accurateLbAdd=nil
    self.criticalLbAdd=nil
    self.avoidLbAdd=nil
    self.decriticalLbAdd=nil
    self.critDmgLb=nil
    self.decritDmgLb=nil

    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end
    if self.effectPlist then
      spriteController:removePlist(self.effectPlist.plist)
      spriteController:removeTexture(self.effectPlist.png)
      self.effectPlist = nil
    end
end
