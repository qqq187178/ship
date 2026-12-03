function smallDialog:showHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
      local sd=smallDialog:new()
      sd:initHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
end

function smallDialog:initHeroInfoDialog(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function tmpFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size 
    
    self.bgLayer:setContentSize(size)
    self:show()

    local heroIcon = heroVoApi:getHeroIcon(heroVo.hid,heroVo.productOrder)
    heroIcon:setPosition(ccp(115,size.height-100))
    heroIcon:setScale(0.8)
    self.bgLayer:addChild(heroIcon)

    -- 添加nameLabel
    local heroName = GetTTFLabel(heroVoApi:getHeroName(heroVo.hid),30)
    heroName:setAnchorPoint(ccp(0,0))
    heroName:setColor(heroVoApi:getHeroColor(heroVo.productOrder))
    heroName:setPosition(ccp(270,size.height-100))
    self.bgLayer:addChild(heroName)

    -- 添加等级
    local heroLevel = GetTTFLabel(getlocal("scheduleChapter",{G_LV() .. heroVo.level,tostring(heroCfg.heroLevel[heroVo.productOrder])}),25)
    heroLevel:setAnchorPoint(ccp(0,0))
    heroLevel:setPosition(ccp(270,size.height-150))
    self.bgLayer:addChild(heroLevel)

    -- 添加光亮线
    local lineSp = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineSp:setPosition(size.width / 2, size.height-200)
    lineSp:setScaleX((size.width - 45) / lineSp:getContentSize().width)
    lineSp:setScaleY(15 / lineSp:getContentSize().height)
    self.bgLayer:addChild(lineSp)

    local atb=heroVoApi:getAddBuffTb(heroVo)--这里通过统一方法获取，删掉下面重复逻辑

    local tb={atk={icon="attributeARP.png",lb={getlocal("dmg"),}},
            hlp={icon="attributeArmor.png",lb={getlocal("hlp"),}},
            hit={icon="skill_01.png",lb={getlocal("sample_skill_name_101"),}},
            eva={icon="skill_02.png",lb={getlocal("sample_skill_name_102"),}},
            cri={icon="skill_03.png",lb={getlocal("sample_skill_name_103"),}},
            res={icon="skill_04.png",lb={getlocal("sample_skill_name_104"),}},
            first={icon="positiveHead.png",lb={getlocal("firstValue"),}},
            critDmg={icon="skill_110.png",lb={getlocal("property_critDmg"),}},
            decritDmg={icon="skill_111.png",lb={getlocal("property_decritDmg"),}},
           }
    local adTb = {}
    for k,v in pairs(heroListCfg[heroVo.hid].heroAtt) do
      table.insert(adTb, k )
    end

    local temH = 75--80
    local temY = 170--270
    local tvDecHeight = 390
    local equipAttList

    local equipOpenLv=base.heroEquipOpenLv or 30
    if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv then
        local newAllAttList={}
        equipAttList,newAllAttList = heroEquipVoApi:getAttListByHid(heroVo.hid,nil,heroVo.productOrder)
        for k,v in pairs(newAllAttList) do
            local ifHas = false
            for kk,vv in pairs(adTb) do
                if vv==v.key then
                    ifHas=true
                    break
                end
            end
            if ifHas==false then
                table.insert( adTb, v.key )
            end
        end
        temH=60--55
        temY=180--285
        tvDecHeight = 360
    end
    -- local lbTb1={}
    -- for i=1,SizeOfTable(heroListCfg[heroVo.hid].heroAtt) do
    for i=1,#adTb do 
        local attackSp = CCSprite:createWithSpriteFrameName(tb[adTb[i]].icon)
        if adTb[i]=="first" then
            attackSp=GetBgIcon(tb[adTb[i]].icon,nil,nil,55)
        end
        local iconScale= 50/attackSp:getContentSize().width
        attackSp:setAnchorPoint(ccp(0,0.5))
        local width=i%2
        local chanWidth=230
        if width==0 then
            width=2
            chanWidth=chanWidth+30
        end
        attackSp:setPosition(ccp(-G_getLS(185, 200)+chanWidth*width,size.height-temY-math.ceil(i/2)*temH))
        self.bgLayer:addChild(attackSp,2)
        attackSp:setScale(iconScale)

        local strLb1=GetTTFLabel(tb[adTb[i]].lb[1],G_getLS(40, 28))
        if adTb[i]=="first" then
            strLb1=GetTTFLabel(tb[adTb[i]].lb[1],G_getLS(40, 28))
        end
        strLb1:setAnchorPoint(ccp(0,0.5))
        strLb1:setPosition(ccp(attackSp:getContentSize().width+10,attackSp:getContentSize().height/2))
        attackSp:addChild(strLb1)

        -- local strLb2=GetTTFLabel("+"..atb[adTb[i]].."%",40)
        local strLb2
        if atb[adTb[i]] then
          local baseValueStr = G_keepNumber(atb[adTb[i]])
          strLb2=GetTTFLabel("+"..baseValueStr.."%",G_getLS(40, 28))
          strLb2:setAnchorPoint(ccp(0,0.5))
          strLb2:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
          attackSp:addChild(strLb2)
          -- lbTb1[i]=strLb2
        end

        local equipOpenLv=base.heroEquipOpenLv or 30
        if base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv and equipAttList and SizeOfTable(equipAttList) then
            if equipAttList[adTb[i]] then
                local strLb3=GetTTFLabel("+"..equipAttList[adTb[i]].value.."%",G_getLS(40, 28))
                if adTb[i]=="first" then
                    strLb3=GetTTFLabel("+"..equipAttList[adTb[i]].value,G_getLS(40, 28))
                end
                strLb3:setAnchorPoint(ccp(0,0.5))
                if strLb2 then
                    strLb3:setPosition(ccp(strLb2:getPositionX()+strLb2:getContentSize().width+5,attackSp:getContentSize().height/2))
                else
                    strLb3:setPosition(ccp(attackSp:getContentSize().width+10+strLb1:getContentSize().width+5,attackSp:getContentSize().height/2))
                    strLb1:setColor(G_ColorGreen)
                end
                attackSp:addChild(strLb3)
                strLb3:setColor(G_ColorGreen)

            end
        end
    end

    --上面已经获取过，这里不再重复
    -- local atb1=heroVoApi:getAddBuffTb(heroVo)
    -- for i=1,SizeOfTable(lbTb1) do
    --   local lb= tolua.cast(lbTb1[i],"CCLabelTTF")
    --   lb:setString("+"..atb1[adTb[i]].."%")
    -- end

    local honorSkills
    local honorSkillNum = 0
    local cellNum=SizeOfTable(heroListCfg[heroVo.hid].skills)
    if heroVoApi:heroHonorIsOpen()==true and heroVo and heroVo.hid then
        honorSkills=heroVoApi:getUsedRealiseSkill(heroVo.hid)
        if honorSkills then
            honorSkillNum = #honorSkills
            cellNum = cellNum + honorSkillNum
        end
    end
    local cellHeight
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
        cellHeight=225
    else
        cellHeight=175
    end
    local function tvCallBack(handler,fn,idx,cel)
          if fn=="numberOfCellsInTableView" then
              return cellNum
          elseif fn=="tableCellSizeForIndex" then
              local tmpSize
              if honorSkills and idx==cellNum - honorSkillNum then
                  tmpSize=CCSizeMake(400,cellHeight+60)
              else
                  tmpSize=CCSizeMake(400,cellHeight)
              end
             return  tmpSize
          elseif fn=="tableCellAtIndex" then
              local cell=CCTableViewCell:new()
              cell:autorelease()
              local rect = CCRect(0, 0, 50, 50);
              local capInSet = CCRect(20, 20, 10, 10);
              local function cellClick(hd,fn,idx)
              end
              
              local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
              backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, cellHeight))
              backSprie:ignoreAnchorPointForPosition(false);
              backSprie:setAnchorPoint(ccp(0,0));
              backSprie:setTag(1000+idx)
              backSprie:setIsSallow(false)
              backSprie:setTouchPriority(-(layerNum-1)*20-2)
              backSprie:setOpacity(0)
              cell:addChild(backSprie,1)

              -- 添加光亮线
              local lineSp = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
              lineSp:setPosition(size.width / 2, 0)
              lineSp:setScaleX((size.width - 45) / lineSp:getContentSize().width)
              lineSp:setScaleY(15 / lineSp:getContentSize().height)
              backSprie:addChild(lineSp)

              local sid
              local lvStr,value
              local isShowHonorSkill = false
              local normalSkillNum = cellNum - honorSkillNum
              if honorSkills and idx>=cellNum - honorSkillNum then
                  if idx == normalSkillNum then
                      local subTitleSp=CCSprite:createWithSpriteFrameName("RankBtnTab_Down.png")
                      subTitleSp:setAnchorPoint(ccp(0,1))
                      subTitleSp:setPosition(ccp(5,cellHeight+50))
                      cell:addChild(subTitleSp,2)
                      local subTitleLb=GetTTFLabelWrap(getlocal("hero_honor_used_honor_skill"),G_getLS(20, 16),CCSizeMake(subTitleSp:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                      subTitleLb:setPosition(getCenterPoint(subTitleSp))
                      subTitleSp:addChild(subTitleLb,1)
                  end

                  sid=honorSkills[idx + 1 - normalSkillNum][1]
                  lvStr,value=heroVoApi:getHeroHonorSkillLvAndValue(heroVo.hid,sid,heroVo.productOrder)
                  isShowHonorSkill = true
              else
                  sid=heroListCfg[heroVo.hid].skills[idx+1][1]
                  lvStr,value=heroVoApi:getHeroSkillLvAndValue(heroVo.hid,sid,heroVo.productOrder)
              end
              
              local iconStr,addStr= heroVoApi:getSkillIconBySid(sid)
              local icon = CCSprite:createWithSpriteFrameName(iconStr)
              icon:setAnchorPoint(ccp(0,0.5))
              icon:setPosition(ccp(0,backSprie:getContentSize().height/2))
              backSprie:addChild(icon)
              if addStr ~= nil then
                 local addIcon = CCSprite:createWithSpriteFrameName(addStr)
                 addIcon:setAnchorPoint(ccp(1,0))
                 addIcon:setPosition(ccp(icon:getContentSize().width -2,2))
                 icon:addChild(addIcon)
              end

              local titleStrHeight = nil
              local lableStrHeight = nil
              if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="in" then
                titleStrHeight=35
                lableStrHeight=120
              else
                titleStrHeight=20
                lableStrHeight=100
              end
              if isShowHonorSkill == false and heroVo.skill[sid]==nil and equipCfg[heroVo.hid]["e1"].awaken.skill then
                  local awakenSkill=equipCfg[heroVo.hid]["e1"].awaken.skill
                  if awakenSkill[sid] then
                    sid=awakenSkill[sid]
                  end
              end

              local skillNameLb=GetTTFLabelWrap(getlocal(heroSkillCfg[sid].name)..lvStr,G_getLS(22,18),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
              skillNameLb:setAnchorPoint(ccp(0,0.5))
              skillNameLb:setColor(G_ColorGreen)
              skillNameLb:setPosition(140,icon:getPositionY()+icon:getContentSize().height/2)
              backSprie:addChild(skillNameLb)

              local skillDescStr = nil
              if isShowHonorSkill == true then
                  skillDescStr = heroVoApi:getHeroHonorSkillDescStr(sid,heroVo)
              else
                  skillDescStr = heroVoApi:getHeroSkillDescStr(sid,heroVo)
              end
              local skillDescLb=GetTTFLabelWrap(skillDescStr,G_getLS(20,16),CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
              skillDescLb:setAnchorPoint(ccp(0,0.5))
              skillDescLb:setPosition(skillNameLb:getPositionX(),(skillNameLb:getPositionY()-skillNameLb:getContentSize().height/2-10)/2)
              backSprie:addChild(skillDescLb)

              if idx+1 >heroVo.productOrder then

                local function touchLuaSpr( ... )           
                end
                local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
                touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
                local rect=CCSizeMake(backSprie:getContentSize().width,backSprie:getContentSize().height)
                touchDialogBg:setContentSize(rect)
                touchDialogBg:setOpacity(200)
                touchDialogBg:setPosition(getCenterPoint(backSprie))
                backSprie:addChild(touchDialogBg,4)


                local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function ()end)
                titleBg:setContentSize(CCSizeMake(120,100))
                titleBg:setPosition(ccp(60,backSprie:getContentSize().height/2))
                backSprie:addChild(titleBg)

                local numLabel = GetTTFLabel(tostring(idx+1),30)
                titleBg:addChild(numLabel)
                numLabel:setPosition(titleBg:getContentSize().width/2-15,titleBg:getContentSize().height/2+20)
                numLabel:setColor(G_ColorRed)

                local spriteStar = CCSprite:createWithSpriteFrameName("StarIcon.png")
                titleBg:addChild(spriteStar)
                spriteStar:setPosition(titleBg:getContentSize().width/2+15,titleBg:getContentSize().height/2+20)
                spriteStar:setScale(0.8)

                local lockLabel = GetTTFLabel(getlocal("activity_fbReward_unlock"),30)
                titleBg:addChild(lockLabel)
                lockLabel:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2-20)
                lockLabel:setColor(G_ColorRed)       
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

    local num = #adTb
    if num>4 then
        tvDecHeight=tvDecHeight+math.ceil((num-4)/2)*temH
    end

      local hd= LuaEventHandler:createHandler(tvCallBack)
      local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-tvDecHeight),nil)
      tv:setAnchorPoint(ccp(0,0))
      tv:setPosition(ccp(30,30))
      tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
      tv:setMaxDisToBottomOrTop(100)
      self.bgLayer:addChild(tv,1)


      
    local function touchDialog()
        if tv:getIsScrolled()==true then
            do return end
          end
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end          
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
end

function smallDialog:showWorldWarCostTanksDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,fleetInfo,battleType)
      local sd=smallDialog:new()
      local dialog=sd:initCostTanksDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,fleetInfo,battleType)
      return sd
end


function smallDialog:initCostTanksDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,fleetInfo,battleType)
    self.isTouch=false
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    inRect = CCRect(268, 50, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,function()end)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    size = CCSizeMake(550,730)
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(getlocal("world_war_fleet_cost_title"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width / 2,self.bgSize.height - 22.5))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    self.refreshData={}

    local posX1, posX2, posY = self.bgSize.width/4, self.bgSize.width/4*3, self.bgSize.height-90

    local desc1=getlocal("world_war_fleet_cost_desc1")
    local descLb1=GetTTFLabelWrap(desc1,G_t4,CCSize(self.bgSize.width/2-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb1:setAnchorPoint(ccp(0.5,0))
    descLb1:setPosition(posX1,posY)
    descLb1:setColor(G_ColorWhite)
    dialogBg:addChild(descLb1,2)

    local desc2=getlocal("world_war_fleet_cost_desc2")
    local descLb2=GetTTFLabelWrap(desc2,G_t4,CCSize(self.bgSize.width/2-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb2:setAnchorPoint(ccp(0.5,0))
    descLb2:setPosition(posX2,posY)
    descLb2:setColor(G_ColorWhite)
    dialogBg:addChild(descLb2,2)

    local descLb3
    if base.tenderSwitch==1 and battleType ~= G_FIGHT_TYPE_LLDJ then
        descLb3=GetTTFLabelWrap(getlocal("tender_buff_serverwar_prompt_1"),G_getLS(20,16),CCSize(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        descLb3:setAnchorPoint(ccp(0.5,0))
        descLb3:setPosition(self.bgSize.width/2,95)
        descLb3:setColor(G_ColorRedFlower)
        dialogBg:addChild(descLb3,2)
    end

    local cellWidth=self.bgSize.width
    local cellHeight=150
    local iSize=100
    local tvNum = SizeOfTable(fleetInfo)
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local tankData=fleetInfo[idx+1]
            if tankData==nil then
                do return cell end
            end

            local tid=tankData[1]
            local num=tankData[2] or 0
            if tankCfg[tid]==nil then
                do return cell end
            end

            local iconStr=tankCfg[tid].icon
            local nameStr=getlocal(tankCfg[tid].name)
            local tankeTransRate
            -- 新军团战
            if battleType and battleType==1 then
                tankeTransRate=allianceWar2Cfg.tankeTransRate
            -- 个人跨服战
            elseif battleType and battleType==2 then
                tankeTransRate=serverWarPersonalCfg.tankeTransRate
            -- 异元战
            elseif battleType and battleType == 3 then
                tankeTransRate = userWarCfg.tankeTransRate
            -- 世界争霸赛
            elseif battleType and battleType==4 then
                tankeTransRate=worldWarCfg.tankeTransRate
            -- 军团跨服战
            elseif battleType and battleType==5 then
                tankeTransRate = serverWarTeamCfg.tankeTransRate
            -- 群雄争霸
            elseif battleType and battleType==6 then
                tankeTransRate = serverWarLocalCfg.tankeTransRate
            -- 远洋出征
            elseif battleType and battleType==7 then
                tankeTransRate = oceanExpeditionCfg.ratio
            elseif battleType and battleType == 46 then
                tankeTransRate = championshipWarVoApi:getWarCfg().tankeTransRate
            elseif battleType and (battleType == G_troopType_platWarTroop1 or battleType == G_troopType_platWarTroop2 or battleType == G_troopType_platWarTroop3) then
                tankeTransRate = platWarVoApi:getPlatWarCfg("tankeTransRate")
            elseif battleType and battleType == G_FIGHT_TYPE_LLDJ then
                tankeTransRate = acLldjVoApi:getExchangem()
            elseif battleType and battleType >= G_FIGHT_TYPE_ServerSea1 and battleType <= G_FIGHT_TYPE_ServerSea3 then
                tankeTransRate = battleType==G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:getCfg("exchangeATroops") or serverSeaWarTeamVoApi:getCfg("exchangeTroops")
            elseif battleType and battleType >= G_FIGHT_TYPE_kingBattle1 and battleType <= G_FIGHT_TYPE_kingBattle3 then
                tankeTransRate = battleType==G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:getCfg("exchangeATroops") or kingBattleVoApi:getCfg("exchangeTroops")
            elseif battleType and battleType == G_FIGHT_TYPE_narrowBattle then
                tankeTransRate = narrowBattleVoApi:getCfg("exchangeRate")
            elseif battleType and battleType == G_FIGHT_TYPE_hhzf1 or battleType == G_FIGHT_TYPE_hhzf2 or battleType == G_FIGHT_TYPE_hhzf3 then
                tankeTransRate = acHhzfVoApi:getCfg().exchangeRate
            elseif battleType and battleType == G_FIGHT_TYPE_hhzfb1 or battleType == G_FIGHT_TYPE_hhzfb2 or battleType == G_FIGHT_TYPE_hhzfb3 then
                tankeTransRate = 1
            else
                tankeTransRate=localWarCfg.tankeTransRate
            end
            local costNum=math.ceil(num/tankeTransRate)

            local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
            cellBg:setContentSize(CCSize(cellWidth - 20, cellHeight-5))
            cellBg:setAnchorPoint(ccp(0.5, 0.5))
            cellBg:setPosition(cellWidth/2, cellHeight/2)
            cell:addChild(cellBg)

            local bgWidth = cellBg:getContentSize().width
            local bgHeight = cellBg:getContentSize().height
            
            local icon1=CCSprite:createWithSpriteFrameName(iconStr)
            icon1:setScale(iSize/icon1:getContentSize().height)
            icon1:setAnchorPoint(ccp(0.5,1))
            icon1:setPosition(ccp(posX1-10,bgHeight-10))
            cellBg:addChild(icon1)

            local icon2=CCSprite:createWithSpriteFrameName(iconStr)
            icon2:setScale(iSize/icon2:getContentSize().height)
            icon2:setAnchorPoint(ccp(0.5,1))
            icon2:setPosition(ccp(posX2-10,bgHeight-10))
            cellBg:addChild(icon2)

            local arrow=CCSprite:createWithSpriteFrameName("newUI_arrow2.png")
            arrow:setPosition(ccp(cellWidth/2,bgHeight/2))
            cellBg:addChild(arrow)

            local newsNumLabel1 = GetTTFLabel(costNum,23)
            newsNumLabel1:setAnchorPoint(ccp(0.5,1))
            newsNumLabel1:setPosition(posX1-10,icon1:getPositionY()-icon1:getContentSize().height*icon1:getScale()-5)
            newsNumLabel1:setColor(G_ColorRed)
            cellBg:addChild(newsNumLabel1,1)

            local newsNumLabel2 = GetTTFLabel(num,23)
            newsNumLabel2:setAnchorPoint(ccp(0.5,1))
            newsNumLabel2:setPosition(posX2-10,newsNumLabel1:getPositionY())
            newsNumLabel2:setColor(G_ColorWhite)
            cellBg:addChild(newsNumLabel2,1)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = posY - 10 - 100
    if descLb3 then
        tvHeight = tvHeight - descLb3:getContentSize().height - 5
    end
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.refreshData.tableView:setPosition(0,posY - 10 - tvHeight)
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(50)

    self:addForbidSp(self.bgLayer,size,layerNum)

    --取消
    local function cancleHandler()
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
    local cancleItem
    if rightBtnStr and rightBtnStr~="" then
        cancleItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",cancleHandler,2,rightBtnStr,G_getLS(22,18))
    else
        cancleItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",cancleHandler,2,getlocal("cancel"),G_getLS(22,18))
    end
    cancleItem:setPosition(size.width-140,55)

    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback()
        end
        self:close()
    end
    local leftStr=getlocal("code_gift")
    if leftBtnStr and leftBtnStr~="" then
        leftStr=leftBtnStr
    end
    local sureItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",sureHandler,2,leftStr,G_getLS(22,18))
    sureItem:setPosition(140,cancleItem:getPositionY())
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:addChild(cancleItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(layerNum-1)*20-6)
    dialogBg:addChild(sureMenu)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW,G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end




-- 显示验证码
function smallDialog:showCheckCodeDialog(layerNum,successCallBack)
      local sd=smallDialog:new()
      local dialog=sd:initCheckCodeDialog(layerNum,successCallBack)
      return sd
end

function smallDialog:initCheckCodeDialog(layerNum,successCallBack)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/CheckCode.plist")
    local function touchHandler()
        
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
      self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    local size=CCSizeMake(520,570+60)
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()


    local function touchDialog()
        
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local LbY = 530+60
    -- 说明文本
    local subLb=GetTTFLabel(getlocal("inputCheckCodeLabel"),22)
    subLb:setPosition(40,LbY)
    subLb:setAnchorPoint(ccp(0,1));
    self.bgLayer:addChild(subLb,2)
    
    local function codeSpHandler()
      
    end
    
    -- 验证码背景
    local codeSp = LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),codeSpHandler)
    -- local codeSp = LuaCCScale9Sprite:createWithSpriteFrameName("smallBlackQuadrateBg.png",CCRect(20, 20, 1, 1),codeSpHandler)
    codeSp:setContentSize(CCSizeMake(364,60))
    codeSp:setPosition(80,LbY-subLb:getContentSize().height-20)
    codeSp:setAnchorPoint(ccp(0,1));
    self.bgLayer:addChild(codeSp,1)

    -- local lineNode = CCNode:create()
    -- lineNode:setContentSize(CCSizeMake(300,60))
    -- lineNode:setPosition(30,codeSp:getContentSize().height)
    -- lineNode:setAnchorPoint(ccp(0,1))
    -- codeSp:addChild(lineNode,4)

    local lineNode = CCNode:create()
    lineNode:setContentSize(CCSizeMake(300,56))
    lineNode:setPosition(0,codeSp:getContentSize().height)
    lineNode:setAnchorPoint(ccp(0,1))
    -- codeSp:addChild(lineNode,4)

    -- 添加遮罩层
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(300,56))
    clipper:setAnchorPoint(ccp(0,1))
    clipper:setPosition(30,codeSp:getContentSize().height-2)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(300,56),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(lineNode)
    codeSp:addChild(clipper)

    -- 生成干扰线
    local function createLine( ... )
        local lineNum = 0
        if lineNode then
            lineNode:removeAllChildrenWithCleanup(true)
        end
        local allLineName = {"yellowPoint.png","bluePoint.png","greenPoint.png","orangePoint.png","purplePoint.png"}
        for i=0,30 do
            local temW = math.random()*100
            if temW>50 and lineNum<12 then
                lineNum=lineNum+1
                local lineX = math.random()*100+lineNode:getContentSize().width/2-50
                local lineY = math.random()*55
                local lineRotation = 1
                if lineY<25 then
                    lineRotation=-math.random()*15
                else
                    lineRotation=math.random()*15
                end
                if lineX<50 then
                    lineX=lineX*2
                end
                local function touchLine( ... )
                  -- body
                end
                local lineName = allLineName[math.ceil(math.random()*(#allLineName))]
                local lineSp1 = LuaCCScale9Sprite:createWithSpriteFrameName(lineName,CCRect(0, 0, 1, 1),touchLine)
                lineSp1:setAnchorPoint(ccp(0.5,0));
                lineSp1:setPosition(lineX,lineY)
                lineNode:addChild(lineSp1,3)
                lineSp1:setContentSize(CCSizeMake(temW*2,4))
                lineSp1:setRotation(lineRotation*3)
            end
            if lineNum>=10 then
                break
            end
        end
    end
    

    local codeLb=GetTTFLabel(getlocal(""),38)
    codeLb:setPosition(codeSp:getContentSize().width/2-codeLb:getContentSize().width/2,codeSp:getContentSize().height-10)
    codeLb:setAnchorPoint(ccp(0,1));
    codeSp:addChild(codeLb,2)
    codeLb:setColor(ccc3(0, 255, 36))--G_ColorGreen2

    local lineSp2 = CCSprite:createWithSpriteFrameName("LineCross.png");
    lineSp2:setAnchorPoint(ccp(0.5,0.5));
    lineSp2:setPosition(self.bgLayer:getContentSize().width/2,codeSp:getPositionY()-codeSp:getContentSize().height-10)
    self.bgLayer:addChild(lineSp2,2)
    lineSp2:setScaleX((self.bgLayer:getContentSize().width-30)/lineSp2:getContentSize().width)
    -- lineSp2:setScaleY(2)
    -- 生成验证码
    local code
    local function createCode()
      local firstNum = math.floor(math.random()*10)
      local secondNum = math.floor(math.random()*10)
      local thirdNum = math.floor(math.random()*10)
      local fourNum = math.floor(math.random()*10)
      code = firstNum..secondNum..thirdNum..fourNum
      local showCodeStr = firstNum.."  "..secondNum.."  "..thirdNum.."  "..fourNum
      codeLb:setString(showCodeStr)
      codeLb:setPosition(codeSp:getContentSize().width/2-codeLb:getContentSize().width/2 - 20,codeSp:getContentSize().height-10)
      createLine()
    end
    local inputCodeStr=""
    createCode()

    -- 显示输入的验证码文本
    local function inputCodeSpHandler( ... )
    end
    local inputCodeSp = LuaCCScale9Sprite:createWithSpriteFrameName("smallGreen2QuadrateBg.png",CCRect(20, 20, 10, 10),inputCodeSpHandler)
    inputCodeSp:setContentSize(CCSizeMake(364,60))
    inputCodeSp:setPosition(self.bgLayer:getContentSize().width/2-inputCodeSp:getContentSize().width/2,codeSp:getPositionY()-codeSp:getContentSize().height-20)
    inputCodeSp:setAnchorPoint(ccp(0,1))
    inputCodeSp:setTouchPriority(-(layerNum-1)*20-3)
    self.bgLayer:addChild(inputCodeSp,1)

    local inputCodeLb=GetTTFLabel("",30)
    inputCodeLb:setPosition(inputCodeSp:getContentSize().width/2-inputCodeLb:getContentSize().width/2,inputCodeSp:getContentSize().height-10)
    inputCodeLb:setAnchorPoint(ccp(0,1));
    inputCodeSp:addChild(inputCodeLb,2)

    -- 刷新验证码
    local function refreshCodeHandler()
      PlayEffect(audioCfg.mouseClick)
      createCode()
      inputCodeStr=""
      inputCodeLb:setString(inputCodeStr)
      inputCodeLb:setPosition(inputCodeSp:getContentSize().width/2-inputCodeLb:getContentSize().width/2,inputCodeSp:getContentSize().height-10)
    end

    -- local refreshBtn = LuaCCScale9Sprite:createWithSpriteFrameName("smallBlackQuadrateBg.png",CCRect(20, 20, 1, 1),refreshCodeHandler)
    -- refreshBtn:setContentSize(CCSizeMake(50,50))
    -- refreshBtn:setPosition(codeSp:getContentSize().width-refreshBtn:getContentSize().width-5,codeSp:getContentSize().height-5)
    -- refreshBtn:setAnchorPoint(ccp(0,1));
    -- refreshBtn:setTouchPriority(-(layerNum-1)*20-3)
    -- codeSp:addChild(refreshBtn,1)

    local refreshIcon = LuaCCSprite:createWithSpriteFrameName("refreshIcon.png",refreshCodeHandler)
    -- refreshIcon:setPosition(refreshBtn:getContentSize().width/2,refreshBtn:getContentSize().height/2)
    refreshIcon:setPosition(codeSp:getContentSize().width-refreshIcon:getContentSize().width-5,codeSp:getContentSize().height/2)
    -- refreshBtn:addChild(refreshIcon)
    refreshIcon:setAnchorPoint(ccp(0,0.5))
    refreshIcon:setTouchPriority(-(layerNum-1)*20-3)
    codeSp:addChild(refreshIcon,1)
    
    -- 初始化输入板，可以升级为动态位置
    local function inputHandler(hd,fn,idx)
      PlayEffect(audioCfg.mouseClick)
      if idx==10 then
          return
      end
      if idx==12 then
          -- 删除键
          if string.len(inputCodeStr)>0 then
              inputCodeStr = string.sub(inputCodeStr,1,(string.len(inputCodeStr)-1))
              inputCodeLb:setString(inputCodeStr)
              inputCodeLb:setPosition(inputCodeSp:getContentSize().width/2-inputCodeLb:getContentSize().width/2,inputCodeSp:getContentSize().height-10)
          end
      else
          -- 输入数字
          if string.len(inputCodeStr)<4 then
              if idx==11 then
                  inputCodeStr=inputCodeStr.."0"
              else
                  inputCodeStr=inputCodeStr..idx
              end
              inputCodeLb:setString(inputCodeStr)
              inputCodeLb:setPosition(inputCodeSp:getContentSize().width/2-inputCodeLb:getContentSize().width/2,inputCodeSp:getContentSize().height-10)
              if string.len(inputCodeStr)==4 then
                  if tostring(inputCodeStr)==tostring(code) then
                      -- 验证成功,需要发奖
                      if successCallBack then
                          successCallBack()
                      end
                      self:close()
                  else
                      -- 验证失败
                      smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("inputCheckCodeError"),30)
                      createCode()
                      inputCodeStr=""
                      inputCodeLb:setString(inputCodeStr)
                      inputCodeLb:setPosition(inputCodeSp:getContentSize().width/2-inputCodeLb:getContentSize().width/2,inputCodeSp:getContentSize().height-10)
                  end
              end
          end
      end
    end
    for i=0,11 do
        local inputBtnSp = LuaCCScale9Sprite:createWithSpriteFrameName("smallGreenQuadrateBg.png",CCRect(20, 20, 10, 10),inputHandler)
        inputBtnSp:setContentSize(CCSizeMake(120,80))
        inputBtnSp:setTouchPriority(-(layerNum-1)*20-3)
        local tmpX = inputCodeSp:getPositionX()+math.floor(i%3)*(inputBtnSp:getContentSize().width+2)
        local tmpY = inputCodeSp:getPositionY()-math.floor(i/3)*(inputBtnSp:getContentSize().height+2)-inputCodeSp:getContentSize().height-8
        inputBtnSp:setPosition(tmpX,tmpY)
        inputBtnSp:setTag(i+1)
        inputBtnSp:setAnchorPoint(ccp(0,1));
        self.bgLayer:addChild(inputBtnSp,1)

        if i ~= 9 and i ~= 11 then
          local inputBtnLb
          if i==10 then
              inputBtnLb=GetTTFLabel("0",30)
          else
              inputBtnLb=GetTTFLabel(tostring(i+1),30)
          end
          inputBtnLb:setPosition(inputBtnSp:getContentSize().width/2,inputBtnSp:getContentSize().height/2)
          -- inputBtnLb:setAnchorPoint(ccp(0,1));
          inputBtnSp:addChild(inputBtnLb,2)
        elseif i ==9 then  

        elseif i ==11 then
          local deleteIcon = CCSprite:createWithSpriteFrameName("deleteIcon.png")
          deleteIcon:setPosition(inputBtnSp:getContentSize().width/2,inputBtnSp:getContentSize().height/2)
          inputBtnSp:addChild(deleteIcon)
        end
    end
    local successStr = getlocal("inputCheckCodeSuccess")
    if G_curPlatName()=="0" then
        local checkcodeNum=CCUserDefault:sharedUserDefault():getIntegerForKey(G_checkCodeKey..playerVoApi:getUid())
        successStr=successStr.."num:"..checkcodeNum
    end
    local rewardLb=GetTTFLabelWrap(successStr,22,CCSize(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rewardLb:setAnchorPoint(ccp(0,0.5))
    rewardLb:setPosition(ccp(40,50))
    self.bgLayer:addChild(rewardLb)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--实名制认证
function smallDialog:showRealNameRegisterDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
      local sd=smallDialog:new()
      sd:initRealNameRegisterDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
      return sd
end


function smallDialog:initRealNameRegisterDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function touchDialog()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local fontSize = 40
    if G_getCurChoseLanguage()=="de" then
        fontSize = 35
    end
    local titleLb=GetTTFLabel(getlocal("realNameRegister"),fontSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2-15,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)
    
    local titleTip = GetTTFLabel(getlocal("realNameRegister_tip"),30)
    titleTip:setAnchorPoint(ccp(0,0))
    titleTip:setPosition(ccp(20,self.bgSize.height - 140))
    self.bgLayer:addChild(titleTip,1)
    titleTip:setColor(G_ColorYellowPro)


    local descLable=GetTTFLabelWrap(getlocal("realNameRegister_desc"),23,CCSize(self.bgSize.width-100,500),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    descLable:setAnchorPoint(ccp(0,0))
    descLable:setPosition(ccp(50,98))
    self.bgLayer:addChild(descLable,7)
    descLable:setColor(G_ColorGreen)

    local sureItem,nameBoxLabel,editNameBox,idBoxLabel,editIdBox

    --姓名start

    -- local inputNameLable = GetTTFLabelWrap(getlocal("realNameRegister_name"),25,CCSizeMake(self.bgSize.width-100,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
    local inputNameLable = GetTTFLabel(getlocal("realNameRegister_name"),25)
    inputNameLable:setAnchorPoint(ccp(0,0))
    inputNameLable:setPosition(ccp(50,self.bgSize.height/2 + 110))
    self.bgLayer:addChild(inputNameLable,1)

    local nameDesLable = GetTTFLabel(getlocal("realNameRegister_name_tip2"),25)
    nameDesLable:setAnchorPoint(ccp(0,0))
    nameDesLable:setPosition(ccp(55 + inputNameLable:getContentSize().width,self.bgSize.height/2 + 110))
    self.bgLayer:addChild(nameDesLable,2)
    nameDesLable:setColor(G_ColorRed)
    
    local function callBackNameHandler(fn,eB,str)
        if sureItem and nameBoxLabel and idBoxLabel then
          local nameStr=nameBoxLabel:getString()
          local idStr = idBoxLabel:getString()
          if nameStr~=nil and nameStr~="" and idStr~=nil or idStr~="" then
            sureItem:setEnabled(true)
          else
            sureItem:setEnabled(false)
          end
        end
    end

    local function tthandler()
    end
    editNameBox=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),tthandler)
    editNameBox:setContentSize(CCSizeMake(self.bgSize.width-100,50))
    editNameBox:setIsSallow(false)
    editNameBox:setTouchPriority(-(layerNum-1)*20-4)
    editNameBox:setPosition(ccp(50+editNameBox:getContentSize().width/2,self.bgSize.height/2 + 65))
    
    nameBoxLabel=GetTTFLabel("",25)
    nameBoxLabel:setAnchorPoint(ccp(0,0.5))
    nameBoxLabel:setPosition(ccp(10,editNameBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=20
    customEditBox:init(editNameBox,nameBoxLabel,"mail_input_bg.png",nil,-(layerNum-1)*20-4,length,callBackNameHandler,nil,nil)
    self.bgLayer:addChild(editNameBox,3)

    --姓名end


    --身份证start

    -- local inputIdLable = GetTTFLabelWrap(getlocal("realNameRegister_id"),25,CCSizeMake(self.bgSize.width-100,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
    local inputIdLable = GetTTFLabel(getlocal("realNameRegister_id"),25)
    inputIdLable:setAnchorPoint(ccp(0,0))
    inputIdLable:setPosition(ccp(50,self.bgSize.height/2 - 5))
    self.bgLayer:addChild(inputIdLable,4)

    local idDescLable = GetTTFLabel(getlocal("realNameRegister_id_tip2"),25)
    idDescLable:setAnchorPoint(ccp(0,0))
    idDescLable:setPosition(ccp(55+inputIdLable:getContentSize().width,self.bgSize.height/2 - 5))
    self.bgLayer:addChild(idDescLable,5)
    idDescLable:setColor(G_ColorRed)
    
    local function callBackIdHandler(fn,eB,str)
        if sureItem and nameBoxLabel and idBoxLabel then
          local nameStr=nameBoxLabel:getString()
          local idStr = idBoxLabel:getString()
          if nameStr~=nil and nameStr~="" and idStr~=nil or idStr~="" then
            sureItem:setEnabled(true)
          else
            sureItem:setEnabled(false)
          end
        end
    end

    editIdBox=LuaCCScale9Sprite:createWithSpriteFrameName("mail_input_bg.png",CCRect(10,10,5,5),tthandler)
    editIdBox:setContentSize(CCSizeMake(self.bgSize.width-100,50))
    editIdBox:setIsSallow(false)
    editIdBox:setTouchPriority(-(layerNum-1)*20-4)
    editIdBox:setPosition(ccp(50+editIdBox:getContentSize().width/2,self.bgSize.height/2 - 50))
    idBoxLabel=GetTTFLabel("",25)
    idBoxLabel:setAnchorPoint(ccp(0,0.5))
    idBoxLabel:setPosition(ccp(10,editIdBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=20
    customEditBox:init(editIdBox,idBoxLabel,"mail_input_bg.png",nil,-(layerNum-1)*20-4,length,callBackIdHandler,nil,nil)
    self.bgLayer:addChild(editIdBox,6)

    --身份证end

    --提交按钮 start
    local function okHandler()
        PlayEffect(audioCfg.mouseClick)

        local nameStr=nameBoxLabel:getString()
        local idStr = idBoxLabel:getString()
        if nameStr==nil or nameStr=="" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_name_tip"),30)
            return
        elseif idStr==nil or idStr=="" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_id_tip"),30)
            return
        else
            local nameFlag = realNameRegisterVoApi:checkName(nameStr)
            if nameFlag then
                local idFlag,age = realNameRegisterVoApi:checkIdentity(idStr)
                if idFlag and age and idFlag == true and age >= 0 then
                    local function finishCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            base.register = 1
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_right"),30) 
                            self:close()
                        end
                    end
                    socketHelper:finishRealNameRegister(finishCallback,age)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_wrong"),30)
                    return
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_wrong"),30)
                return
            end
        end
    end
    sureItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",okHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(size.width/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(sureMenu)
    sureItem:setEnabled(false)
    --提交按钮 end

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--关卡扫荡面板
function smallDialog:showChallageRaidDialog(chapter,index,layerNum,successCallBack,closeCallBack,isElite,heroEquipExploreId,medalData)
      local sd=smallDialog:new()
      local dialog=sd:initChallageRaidDialog(chapter,index,layerNum,successCallBack,closeCallBack,isElite,heroEquipExploreId,medalData)
      return sd
end

-- isElite：是否是精英关卡,heroEquipExploreId将领装备探索ID
function smallDialog:initChallageRaidDialog(chapter,index,layerNum,successCallBack,closeCallBack,isElite,heroEquipExploreId,medalData)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=isuseami

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    
    local size = CCSizeMake(540,550)
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function touchDialog()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
          closeCallBack()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.bgSize.width - 30, self.bgSize.height - 23)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleLb=GetTTFLabel(getlocal("elite_challenge_raid_btn"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-22.5))
    dialogBg:addChild(titleLb)
    
    local chapterL= getlocal("challenge_raid_chapter",{tostring(chapter)})

    local indexL = getlocal("check_point_title",{tostring(index)})
    
    -- local checkY = 230
    -- local checkIconTb = {}
    local selectRepairType = 1

    local bgSprie = G_addSp_noPlist(self.bgLayer, "public/medal/medalRaidBanner.jpg", ccp(self.bgSize.width/2, self.bgSize.height-50), {anchorCcp=ccp(0.5,1), childNum=1})
    -- 顶上的一行描述
    local titleTip = GetTTFLabelWrap(getlocal("challenge_raid_repairDes",{chapterL,indexL}),G_t15,CCSize(self.bgSize.width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleTip:setAnchorPoint(ccp(0, 0.5))
    titleTip:setPosition(ccp(15, G_getH(bgSprie) - 25))
    titleTip:setColor(G_subTitleColor)
    bgSprie:addChild(titleTip,1)

    -- 过关条件
    local descTip = GetTTFLabelWrap(getlocal("raid_desc_tip",{chapterL,indexL}),30,CCSize(self.bgSize.width-40,0),G_getLS(kCCTextAlignmentCenter,kCCTextAlignmentLeft),kCCVerticalTextAlignmentCenter)
    descTip:setAnchorPoint(ccp(0.5,0.5))
    descTip:setPosition(ccp(G_getW(bgSprie)/2, G_getH(bgSprie)-115))
    bgSprie:addChild(descTip,1)

    --玩家自行设定扫荡次数 start
    local sliderY = 40
    local sliderX = 320
    local energy=playerVoApi:getEnergy()
    if isElite ~= nil and elitePointVoApi then
        local needEnergy = 2
        if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.consumeEnergy then
            needEnergy = elitePointCfg.commonCfg.consumeEnergy
        end
        energy = math.floor(energy/needEnergy)
        local num=elitePointVoApi:getEliteBattleNum()
        if num < energy then
          energy = num
        end
    elseif heroEquipExploreId ~= nil and heroEquipChallengeVoApi then
        local chapterId,pointId=heroEquipChallengeVoApi:getChapterIdByPointId(heroEquipExploreId)

        local needEnergy = 2
        if hChallengeCfg and hChallengeCfg.useEnergy then
            needEnergy = hChallengeCfg.useEnergy
        end
        energy = math.floor(energy/needEnergy)--得到当前能量最多支持扫荡的次数
        --curNum 当前关卡剩余可攻打次数
        local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(chapterId,pointId)
        if curNum < energy then
          energy = curNum
        end
    elseif medalData ~= nil and medalVoApi then
        energy = medalVoApi:getLeftFuBenNum()
    end

    if energy > 20 then
      energy = 20
    end
    
    local sliderBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, 100), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-10, 120), {anchorCcp=ccp(0.5,0), childNum=2} )
    -- 下面的一行描述
    local descStr
    if medalData ~= nil then
        descStr = getlocal("challenge_raid_repairTip_medal") 
    elseif isElite==nil and heroEquipExploreId == nil then
        descStr = getlocal("challenge_raid_repairTip")  
    else
        descStr = getlocal("challenge_raid_repairTip_new")
    end
    local descLable = G_addWrapLb(sliderBg, ccp(G_getW(sliderBg)/2, G_getH(sliderBg)-10), descStr, G_getLS(20,16), G_getW(sliderBg)-20, {anchorCcp=ccp(0.5, 1),lbType="center",fColor=G_ColorRed})

    -- 次数底
    local bgSp = CCSprite:createWithSpriteFrameName("newUI_numBkg.png")
    bgSp:setAnchorPoint(ccp(0.5,0.5))
    bgSp:setPosition(70,sliderY)
    sliderBg:addChild(bgSp, 2)

    local m_numLb=GetTTFLabel(" ",G_getLS(20, 18))
    m_numLb:setPosition(getCenterPoint(bgSp))
    bgSp:addChild(m_numLb,6)

    local function sliderTouch(handler,object)
      if newGuidMgr:isNewGuiding() == true then
          do
            return
          end
      end

      local count = math.floor(object:getValue())
      m_numLb:setString(count)
    end

    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-2)
    slider:setIsSallow(true)
    
    slider:setMinimumValue(1)
    
    slider:setMaximumValue(energy)
    
    slider:setValue(energy)
    slider:setPosition(ccp(sliderX,sliderY))
    sliderBg:addChild(slider,1)
    m_numLb:setString(math.floor(slider:getValue()))
    
    
    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1)
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
        end
    end
    
    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(sliderX + G_getW(slider)/2 + 40,sliderY))
    sliderBg:addChild(addSp,6)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3)
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(sliderX - G_getW(slider)/2 - 40,sliderY))
    sliderBg:addChild(minusSp,6)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3)
    --玩家自行设定扫荡次数 end

    local fontSize = 25
    if G_getCurChoseLanguage()=="nl" then
      fontSize = 20
    end
    --扫荡1次按钮 start
    local function oneHandler()
      PlayEffect(audioCfg.mouseClick)
      local selectTimes = math.floor(slider:getValue())--扫荡次数
      if selectTimes >= 1  and successCallBack then
        successCallBack(selectTimes,selectRepairType,isElite,heroEquipExploreId,medalData)
      end
      self:close()
    end
    local oneItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",oneHandler,nil,getlocal("elite_challenge_raid_btn"),fontSize)
    local oneMenu=CCMenu:createWithItem(oneItem)
    oneMenu:setPosition(ccp(size.width*0.5,50))
    oneMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(oneMenu,7)
    --扫荡1次按钮 end

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    self:show()
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:showAcWanchengjieRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,showType,reward)
      local sd=smallDialog:new()
      local dialog=sd:initAcWanchengjieRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,showType,reward)
      return sd
end
function smallDialog:initAcWanchengjieRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,showType,reward)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local platStr = ""
    -- if(G_isJapan() == true) then
      platStr = "_ja"
    -- end
    local title=getlocal("activity_wanshengjiedazuozhan_pumpkin"..showType..platStr)..getlocal("activity_wanshengjiedazuozhan_reward_pool")
    
    local titleLb=GetTTFLabelWrap(title,30,CCSize(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-50))
    self.bgLayer:addChild(titleLb)

    local lineSp =CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setScaleX(size.width/lineSp:getContentSize().width)
    lineSp:setScaleY(1.2)
    lineSp:setPosition(ccp(size.width/2,size.height-80))
    self.bgLayer:addChild(lineSp,2)

    local strSize2 = 22
    local needPos = 5
    if G_getCurChoseLanguage() =="cn" and G_getCurChoseLanguage() =="ja" and G_getCurChoseLanguage() =="ko" and G_getCurChoseLanguage() =="tw" then
      strSize2 =25
      needPos = 20
    end 
    local tvWidth=size.width-60
    local tvHeight=250
    local fy=0
    local iconSize = 100
    local lens = 2
    if(showType == 3) then
      lens = 1
    end
    for i=1,lens do
        if i == 1 then
            iconSize = 100
        else
            iconSize = 75
        end

        local px,py=20,size.height-150-320*(i-1)
        local tabItemSp=CCSprite:createWithSpriteFrameName("RankBtnTab_Down.png")
        local lbStr=getlocal("activity_wanshengjiedazuozhan_tab"..i)
        local lb=GetTTFLabelWrap(lbStr,20,CCSizeMake(tabItemSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItemSp))
        tabItemSp:addChild(lb)
        tabItemSp:setAnchorPoint(ccp(0,0))
        tabItemSp:setPosition(ccp(px+10,py))
        self.bgLayer:addChild(tabItemSp,1)

        local descLb=GetTTFLabelWrap(getlocal("activity_wanshengjiedazuozhan_reward_desc"),strSize2,CCSizeMake(380,55),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0))
        descLb:setPosition(ccp(px+10+tabItemSp:getContentSize().width+needPos,py+5))
        self.bgLayer:addChild(descLb,1)

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20,20,10,10),function ()end)
        tvBg:setTouchPriority(-(layerNum-1)*20-1)
        tvBg:setContentSize(CCSizeMake(tvWidth+10,tvHeight+10))
        tvBg:ignoreAnchorPointForPosition(false)
        tvBg:setAnchorPoint(ccp(0,1))
        tvBg:setPosition(ccp(px,py))
        -- tvBg:setIsSallow(true)
        self.bgLayer:addChild(tvBg,1)

        local awardTb
        if reward and reward[i] then
            awardTb=FormatItem(reward[i],nil,true)
        end
        local num=math.ceil(SizeOfTable(awardTb)/4)
        if awardTb and SizeOfTable(awardTb)>0 then
            local function tvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return 1
                elseif fn=="tableCellSizeForIndex" then
                    local tmpSize=CCSizeMake(tvWidth,num*125)
                    return tmpSize
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local cellHeight=num*125
                    for k,v in pairs(awardTb) do
                        local posx,posy=60+120*((k-1)%4),cellHeight-65-120*math.floor((k-1)/4)
                        local function clickIcon(parm)
                            PlayEffect(audioCfg.mouseClick)
                            local item = parm[1]
                            local itemNum = parm[2]
                            if item.type == "h" and item.eType == "h" then
                                require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
                                local heroId = "h"..item.id
                                local td = acHuoxianmingjiangHeroInfoDialog:new(heroId,itemNum)
                                local dialog = td:init("PanelHeaderPopup.png",layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
                                sceneGame:addChild(dialog,layerNum+1)
                                return false
                            end
                            return true
                        end
                        local sp,scale=G_getItemIcon(v,iconSize,true,layerNum,clickIcon,self["acTv"..i],nil,nil,{v,v.num})
                        sp:setPosition(ccp(posx,posy))
                        sp:setTouchPriority(-(layerNum-1)*20-2)
                        cell:addChild(sp)
                        if v and v.type=="h" and v.eType=="h" then
                        else
                            local lb=GetTTFLabel("x"..FormatNumber(v.num),25)
                            lb:setAnchorPoint(ccp(1,0))
                            lb:setPosition(ccp(sp:getContentSize().width-5,5))
                            sp:addChild(lb)
                            lb:setScale(1/scale)
                        end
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
            local cellWidth=self.bgLayer:getContentSize().width-40
            local hd= LuaEventHandler:createHandler(tvCallBack)
            self["acTv"..i]=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
            self["acTv"..i]:setTableViewTouchPriority(-(layerNum-1)*20-3)
            self["acTv"..i]:setPosition(ccp(5,5))
            tvBg:addChild(self["acTv"..i],2)
            self["acTv"..i]:setMaxDisToBottomOrTop(120)
        end

        local function sureHandler()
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
        local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("ok"),25)
        local sureMenu=CCMenu:createWithItem(sureItem)
        sureMenu:setPosition(ccp(size.width/2,70))
        sureMenu:setTouchPriority(-(layerNum-1)*20-5)
        self.bgLayer:addChild(sureMenu)

        local function forbidClick()
        end
        local rect2 = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        if i==1 then
            local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
            topforbidSp:setTouchPriority(-(layerNum-1)*20-4)
            topforbidSp:setContentSize(CCSize(size.width,size.height-py))
            topforbidSp:setAnchorPoint(ccp(0,0))
            topforbidSp:setPosition(ccp(0,py))
            self.bgLayer:addChild(topforbidSp)
            topforbidSp:setVisible(false)

            fy=py
        elseif i==2 then
            local middleforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
            middleforbidSp:setTouchPriority(-(layerNum-1)*20-4)
            middleforbidSp:setContentSize(CCSize(size.width,fy-py-tvBg:getContentSize().height))
            middleforbidSp:setAnchorPoint(ccp(0,0))
            middleforbidSp:setPosition(ccp(0,py))
            self.bgLayer:addChild(middleforbidSp)
            middleforbidSp:setVisible(false)

            local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
            bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
            bottomforbidSp:setContentSize(CCSize(size.width,py-tvBg:getContentSize().height))
            bottomforbidSp:setAnchorPoint(ccp(0,0))
            bottomforbidSp:setPosition(ccp(0,0))
            self.bgLayer:addChild(bottomforbidSp)
            bottomforbidSp:setVisible(false)
        end
    end

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--bgSrc:背景图片 size:背景尺寸 fullRect:全屏尺寸 inRect:拉伸规则 isuseami:动态渲染 layerNum:层级 textContnt:文字内容 textSize:文字大小 isOwn 数量是否显示成拥有数量
function smallDialog:showTaskDescDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textSize,item)
    local sd=smallDialog:new()
    local dialog=sd:initTaskDescDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textSize,item)
    return sd
end

function smallDialog:initTaskDescDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textSize,item)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function tmpFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    local sid=item.sid
    local taskVo = taskVoApi:getTaskFromCfg(sid)
    local taskDescStr=taskVoApi:getTaskInfoById(taskVo.sid,false)
    local pic=taskVo.style
    local startIndex,endIndex=string.find(pic,"^rank(%d+).png$")
    local icon
    if startIndex~=nil and endIndex~=nil then
        icon = GetBgIcon(pic)
    else
        icon = CCSprite:createWithSpriteFrameName(pic)
    end
    icon:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(icon,1)
    if icon:getContentSize().width>100 then
        icon:setScale(100/150)
    end

    local txtSize = 25
    if textSize then
        txtSize = textSize
    end
    local descLable = GetTTFLabelWrap(taskDescStr,txtSize,CCSize(size.width-140,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLable:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(descLable,1)
    
    local descHeight = descLable:getContentSize().height
    descHeight = descHeight>size.height and descHeight+50 or size.height

    self.bgLayer:setContentSize(CCSizeMake(size.width,descHeight))

    icon:setPosition(ccp(20,dialogBg:getContentSize().height/2))
    descLable:setPosition(ccp(icon:getPositionX()+120,dialogBg:getContentSize().height/2))

    self:show()
    local function touchDialog()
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
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(false)
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
end

function smallDialog:showWorldWarFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      local sd=smallDialog:new()
      local dialog=sd:initWorldWarFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      return sd
end

function smallDialog:initWorldWarFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,callBackHandler)
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function touchDialog()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if title then
        local titleLb=GetTTFLabel(title,40)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end


    self.type="worldWarFlowerInfoDialog"
    self.refreshData={}
    self.refreshData.timeTb={}
    self.refreshData.label={}
    self.refreshData.wwrewardItem={}

    base:addNeedRefresh(self)


    local num=worldWarVoApi:getTotalBetListNum()
    if num==0 then
        local noFlowerLb=GetTTFLabelWrap(getlocal("serverwar_no_flower"),30,CCSize(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noFlowerLb:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(noFlowerLb,1)
        noFlowerLb:setColor(G_ColorYellowPro)
    else
        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                -- local cellNum=worldWarVoApi:getTotalBetListNum()
                -- return cellNum
                return num
            elseif fn=="tableCellSizeForIndex" then
                local cellWidth=self.bgSize.width-40
                local cellHeight=260
                local tmpSize=CCSizeMake(cellWidth,cellHeight)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellWidth=self.bgSize.width-40
                local cellHeight=260

                local betList=worldWarVoApi:getTotalBetList()
                -- local list={}
                -- for k,v in pairs(betList) do
                --     if v then
                --         table.insert(list,v)
                --     end
                -- end
                -- local function sortFunc(a,b)
                --     if a and b and a.roundID and b.roundID then
                --         return tonumber(a.roundID)>tonumber(b.roundID)
                --     end
                -- end
                -- table.sort(list,sortFunc)
                local list=betList
                local betVo=list[idx+1]   
                local bType=betVo.type        --战斗类型，1大师，2精英
                local roundID=betVo.roundID    --献花的轮次ID
                -- local groupID=betVo.groupID    --给胜者组献花是1, 给败者组献花是2
                local battleID=betVo.battleID  --献花的场次ID
                local playerID=betVo.playerID  --投注的选手ID
                local times=betVo.times        --投注的次数
                local hasGet=betVo.hasGet      --是否已经领取
                local battleVo=worldWarVoApi:getBattleData(bType,roundID,battleID)

                if battleVo==nil then
                    do return cell end
                end
                local isWin
                if battleVo.winnerID then
                    if playerID==battleVo.winnerID then
                        isWin=true
                    else
                        isWin=false
                    end
                end

                local timeList=worldWarVoApi:getBattleTimeList(bType)
                local time=timeList[roundID]
                local endTime=time+(worldWarCfg.battleTime*3)
                self.refreshData.timeTb[idx+1]=endTime

                local flowerNum=worldWarVoApi:getSendFlowerNum(bType,roundID,times) or 0
                local point=worldWarVoApi:getSendFlowerNum(bType,roundID,times,true,isWin) or 0
                local playerVo=worldWarVoApi:getPlayer(playerID)

                local server1=""
                local server2=""
                local name1=""
                local name2=""
                local target=""
                if battleVo then
                    if battleVo.player1 then
                        server1="【"..battleVo.player1.serverName.."】"
                        name1=battleVo.player1.name
                    end
                    if battleVo.player2 then
                        server2="【"..battleVo.player2.serverName.."】"
                        name2=battleVo.player2.name
                    end
                end
                if playerVo then
                    target=playerVo.name
                end

                local roundStatus=worldWarVoApi:getRoundStatus(bType,roundID)
                if roundStatus<21 then
                    status=0 --等待中
                elseif roundStatus>=21 and roundStatus<30 then
                    status=1 --正在进行
                elseif roundStatus>=30 then
                    status=2 --结束
                end

                local canReward=false
                local isReward=false 
                if hasGet==1 then
                    isReward=true
                end
                if status==2 then
                    canReward=true
                end

                local lbSize=20
                if G_getCurChoseLanguage()=="ru" then
                    lbSize=16
                end
                local function touch()
                end
                local bgSprie
                if canReward==true and isReward==false then
                    bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),touch)
                else
                    bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
                end
                bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(bgSprie,1)

                local tStr=G_getDataTimeStr(time)
                local titleStr=worldWarVoApi:getRoundTitleStr(roundID,battleID,bType)
                local roundStr=getlocal("world_war_send_flower_round",{tStr,titleStr})
                -- roundStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local roundLable = GetTTFLabelWrap(roundStr,22,CCSize(cellWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                roundLable:setAnchorPoint(ccp(0,0.5))
                roundLable:setPosition(ccp(10,cellHeight-35))
                cell:addChild(roundLable,1)
                roundLable:setColor(G_ColorYellowPro)

                local lineSp1=CCSprite:createWithSpriteFrameName("LineCross.png")
                lineSp1:setAnchorPoint(ccp(0.5,0.5))
                lineSp1:setScaleX(cellWidth/lineSp1:getContentSize().width)
                lineSp1:setPosition(ccp(cellWidth/2,cellHeight-65))
                cell:addChild(lineSp1,1)

                local pHeight=cellHeight-110
                local spWidth=110
                local spHeight=60
                if status==2 then
                    local function replayHandler()
                        if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            
                            local function callback()
                                if battleVo then
                                    worldWarVoApi:showBattleDialog(bType,battleVo,false,layerNum)
                                end
                            end
                            worldWarVoApi:getScheduleInfo(bType,callback)
                        end
                    end
                    local replayItem=GetButtonItem("cameraBtn.png","cameraBtn_down.png","cameraBtn_down.png",replayHandler,2,nil,nil)
                    local replayMenu=CCMenu:createWithItem(replayItem)
                    replayMenu:setPosition(ccp(cellWidth/2,pHeight))
                    replayMenu:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(replayMenu,3)

                    local rect = CCRect(0, 0, 37, 36)
                    local capInSet = CCRect(15, 15, 10, 10)
                    local function cellClick(hd,fn,idx)
                    end
                    local winnerBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("winnerBg.png",capInSet,cellClick)
                    winnerBgSp:setContentSize(CCSizeMake(spWidth,spHeight))
                    winnerBgSp:ignoreAnchorPointForPosition(false)
                    winnerBgSp:setAnchorPoint(ccp(0.5,0.5))
                    -- winnerBgSp:setPosition(cellWidth/2,pHeight)
                    winnerBgSp:setIsSallow(false)
                    winnerBgSp:setTouchPriority(-(layerNum-1)*20-1)
                    cell:addChild(winnerBgSp,1)
                    local winLb=GetTTFLabel(getlocal("fight_content_result_win"),lbSize)
                    cell:addChild(winLb,2)

                    local loserBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("loserBg.png",capInSet,cellClick)
                    loserBgSp:setContentSize(CCSizeMake(spWidth,spHeight))
                    loserBgSp:ignoreAnchorPointForPosition(false)
                    loserBgSp:setAnchorPoint(ccp(0.5,0.5))
                    -- loserBgSp:setPosition(cellWidth/2,pHeight)
                    loserBgSp:setIsSallow(false)
                    loserBgSp:setTouchPriority(-(layerNum-1)*20-1)
                    cell:addChild(loserBgSp,1)
                    local loseLb=GetTTFLabel(getlocal("fight_content_result_defeat"),lbSize)
                    cell:addChild(loseLb,2)

                    local isLeftWin=false
                    if battleVo.id1==battleVo.winnerID then
                        isLeftWin=true
                    end
                    if isLeftWin==true then
                        -- winnerBgSp:setAnchorPoint(ccp(1,0.5))
                        -- loserBgSp:setAnchorPoint(ccp(0,0.5))
                        winnerBgSp:setPosition(cellWidth/2-spWidth/2,pHeight)
                        loserBgSp:setPosition(cellWidth/2+spWidth/2,pHeight)
                        loserBgSp:setRotation(180)

                        winLb:setPosition(ccp(cellWidth/2-70,pHeight))
                        loseLb:setPosition(ccp(cellWidth/2+70,pHeight))
                    else
                        -- winnerBgSp:setAnchorPoint(ccp(0,0.5))
                        -- loserBgSp:setAnchorPoint(ccp(1,0.5))
                        loserBgSp:setPosition(cellWidth/2-spWidth/2,pHeight)
                        winnerBgSp:setPosition(cellWidth/2+spWidth/2,pHeight)
                        winnerBgSp:setRotation(180)

                        winLb:setPosition(ccp(cellWidth/2+70,pHeight))
                        loseLb:setPosition(ccp(cellWidth/2-70,pHeight))
                    end
                elseif status==1 then
                    local cdTime=endTime-base.serverTime
                    if cdTime<0 then
                        cdTime=0
                    end
                    local resultStr=getlocal("serverwar_result")..GetTimeStr(cdTime)
                    local resultLb=GetTTFLabel(resultStr,lbSize)
                    resultLb:setPosition(ccp(cellWidth/2,pHeight+25))
                    cell:addChild(resultLb,1)
                    resultLb:setColor(G_ColorYellowPro)
                    self.refreshData.label[idx+1]=resultLb

                    local function cellClick(hd,fn,idx)
                    end
                    local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),cellClick)
                    lbBg:setContentSize(CCSizeMake(spWidth*2,40))
                    lbBg:ignoreAnchorPointForPosition(false)
                    lbBg:setAnchorPoint(ccp(0.5,0.5))
                    lbBg:setPosition(ccp(cellWidth/2,pHeight-13))
                    lbBg:setIsSallow(false)
                    lbBg:setTouchPriority(-(layerNum-1)*20-1)
                    cell:addChild(lbBg,1)
                    local statusStr=getlocal("serverwar_ongoing")..getlocal("serverwar_dot")
                    local statusLb=GetTTFLabel(statusStr,lbSize)
                    statusLb:setPosition(getCenterPoint(lbBg))
                    lbBg:addChild(statusLb,1)
                elseif status==0 then
                    local function cellClick(hd,fn,idx)
                    end
                    local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("mainChatBgTo.png",CCRect(10,10,5,5),cellClick)
                    lbBg:setContentSize(CCSizeMake(spWidth*2,40))
                    lbBg:ignoreAnchorPointForPosition(false)
                    lbBg:setAnchorPoint(ccp(0.5,0.5))
                    lbBg:setPosition(ccp(cellWidth/2,pHeight))
                    lbBg:setIsSallow(false)
                    lbBg:setTouchPriority(-(layerNum-1)*20-1)
                    cell:addChild(lbBg,1)
                    local statusStr=getlocal("serverwar_waiting")..getlocal("serverwar_dot")
                    local statusLb=GetTTFLabel(statusStr,lbSize)
                    statusLb:setPosition(getCenterPoint(lbBg))
                    lbBg:addChild(statusLb,1)
                end


                -- server1="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                -- server2="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local wSpace=75
                local hSpace=0
                local serverLb1=GetTTFLabelWrap(server1,lbSize,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                serverLb1:setAnchorPoint(ccp(0.5,0))
                serverLb1:setPosition(ccp(wSpace,pHeight+hSpace))
                cell:addChild(serverLb1,1)

                local serverLb2=GetTTFLabelWrap(server2,lbSize,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                serverLb2:setAnchorPoint(ccp(0.5,0))
                serverLb2:setPosition(ccp(cellWidth-wSpace,pHeight+hSpace))
                cell:addChild(serverLb2,1)

                local nameLb1=GetTTFLabel(name1,lbSize)
                nameLb1:setAnchorPoint(ccp(0.5,1))
                nameLb1:setPosition(ccp(wSpace,pHeight-hSpace))
                cell:addChild(nameLb1,1)

                local nameLb2=GetTTFLabel(name2,lbSize)
                nameLb2:setAnchorPoint(ccp(0.5,1))
                nameLb2:setPosition(ccp(cellWidth-wSpace,pHeight-hSpace))
                cell:addChild(nameLb2,1)

                local lineSp2=CCSprite:createWithSpriteFrameName("LineCross.png")
                lineSp2:setAnchorPoint(ccp(0.5,0.5))
                lineSp2:setScaleX(cellWidth/lineSp2:getContentSize().width)
                lineSp2:setPosition(ccp(cellWidth/2,cellHeight-155))
                cell:addChild(lineSp2,1)

               
                
                local lbHeight=60
                local hLbSpace=25
                local sendFlowerLb=GetTTFLabel(getlocal("serverwar_send_flower"),lbSize)
                sendFlowerLb:setAnchorPoint(ccp(0,0.5))
                sendFlowerLb:setPosition(ccp(10,lbHeight+hLbSpace))
                cell:addChild(sendFlowerLb,1)
                local flowerNumLb=GetTTFLabel(flowerNum,lbSize)
                flowerNumLb:setAnchorPoint(ccp(0,0.5))
                flowerNumLb:setPosition(ccp(sendFlowerLb:getContentSize().width+8,lbHeight+hLbSpace))
                cell:addChild(flowerNumLb,1)
                flowerNumLb:setColor(G_ColorGreen)

                local sendToLb=GetTTFLabel(getlocal("serverwar_send_to"),lbSize)
                sendToLb:setAnchorPoint(ccp(0,0.5))
                sendToLb:setPosition(ccp(10,lbHeight))
                cell:addChild(sendToLb,1)
                local targetLb=GetTTFLabel(target,lbSize)
                targetLb:setAnchorPoint(ccp(0,0.5))
                targetLb:setPosition(ccp(sendToLb:getContentSize().width+8,lbHeight))
                cell:addChild(targetLb,1)
                targetLb:setColor(G_ColorGreen)

                local getPointLb=GetTTFLabel(getlocal("serverwar_get_point"),lbSize)
                getPointLb:setAnchorPoint(ccp(0,0.5))
                getPointLb:setPosition(ccp(10,lbHeight-hLbSpace))
                cell:addChild(getPointLb,1)
                local pointStr=""
                if status~=2 then
                    pointStr=getlocal("waiting")
                elseif isWin==true then
                    pointStr=getlocal("fight_content_result_win").."+"..point
                else
                    pointStr=getlocal("fight_content_result_defeat").."+"..point
                end
                local pointLb=GetTTFLabel(pointStr,lbSize)
                pointLb:setAnchorPoint(ccp(0,0.5))
                pointLb:setPosition(ccp(getPointLb:getContentSize().width+8,lbHeight-hLbSpace))
                cell:addChild(pointLb,1)
                pointLb:setColor(G_ColorGreen)

                local hadRewardLable = GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                hadRewardLable:setAnchorPoint(ccp(0.5,0.5))
                hadRewardLable:setPosition(ccp(cellWidth-75,lbHeight))
                cell:addChild(hadRewardLable,1)
                hadRewardLable:setColor(G_ColorGreen)
                hadRewardLable:setVisible(false)

                if isReward==true then
                    -- local hadRewardLable = GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    -- hadRewardLable:setAnchorPoint(ccp(0.5,0.5))
                    -- hadRewardLable:setPosition(ccp(cellWidth-75,lbHeight))
                    -- cell:addChild(hadRewardLable,1)
                    -- hadRewardLable:setColor(G_ColorGreen)
                    hadRewardLable:setVisible(true)
                elseif canReward==true then
                    local function wwrewardHandler()
                        if self.refreshData.wwrewardItem and self.refreshData.wwrewardItem[idx+1] then
                            self.refreshData.wwrewardItem[idx+1]:setEnabled(false)
                        end
                        if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)

                            local function callback1(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    print("bType",bType)
                                    print("roundID",roundID)
                                    print("point",point)
                                    worldWarVoApi:betReward(bType,roundID,point)
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_reward_point",{point}),30)
                                    if self.refreshData.wwrewardItem and self.refreshData.wwrewardItem[idx+1] then
                                        self.refreshData.wwrewardItem[idx+1]:setVisible(false)
                                        self.refreshData.wwrewardItem[idx+1]:setEnabled(false)
                                        hadRewardLable:setVisible(true)
                                    end

                                    if callBackHandler then
                                        callBackHandler()
                                    end
                                    
                                    -- if self and self.refreshData and self.refreshData.tableView then
                                    --     self.refreshData.timeTb=nil
                                    --     self.refreshData.label=nil
                                    --     self.refreshData.timeTb={}
                                    --     self.refreshData.label={}
                                    --     local recordPoint = self.refreshData.tableView:getRecordPoint()
                                    --     self.refreshData.tableView:reloadData()
                                    --     self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    -- end
                                end
                            end
                            local matchId=worldWarVoApi:getWorldWarId()
                            local detailId=worldWarVoApi:getConnectId(matchId,roundID,battleID)
                            local uid=playerVoApi:getUid()
                            local jointype=bType
                            socketHelper:worldwarGetbetreward(matchId,detailId,uid,jointype,callback1)
                        end
                    end
                    self.refreshData.wwrewardItem[idx+1]=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",wwrewardHandler,2,getlocal("activity_continueRecharge_reward"),25)
                    self.refreshData.wwrewardItem[idx+1]:setScale(0.8)
                    local rewardMenu=CCMenu:createWithItem(self.refreshData.wwrewardItem[idx+1])
                    rewardMenu:setPosition(ccp(cellWidth-75,lbHeight))
                    rewardMenu:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(rewardMenu,1)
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
        local cellWidth=self.bgLayer:getContentSize().width-40
        local hd= LuaEventHandler:createHandler(tvCallBack)
        self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-190),nil)
        self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.refreshData.tableView:setPosition(ccp(20,100))
        self.bgLayer:addChild(self.refreshData.tableView,2)
        self.refreshData.tableView:setMaxDisToBottomOrTop(120)

        self:addForbidSp(self.bgLayer,size,layerNum)
    end

    if worldWarVoApi:checkStatus()<30 then
        --去献花
        local function sendFlowerHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            if callback then
                if callback()==true then
                    self:close()
                end
            else
                self:close()
            end
        end
        local sendFlowerItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sendFlowerHandler,2,getlocal("serverwar_go_send_flower"),25)
        local sendFlowerMenu=CCMenu:createWithItem(sendFlowerItem);
        sendFlowerMenu:setPosition(ccp(dialogBg:getContentSize().width/2,55))
        sendFlowerMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(sendFlowerMenu)
        self.refreshData.sendFlowerMenu=sendFlowerMenu
    end


    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:showTableViewRewardSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler)
      local sd=smallDialog:new()
      sd:initTableViewRewardSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler)
end

function smallDialog:showUseHeroExpBookDialog(layerNum,successCallBack)
      local sd=smallDialog:new()
      local dialog=sd:initUseHeroExpBookDialog(layerNum,successCallBack)
      return sd
end

function smallDialog:initUseHeroExpBookDialog(layerNum,successCallBack)
    self.isTouch=istouch
    self.isUseAmi=isuseami

    local size=CCSizeMake(540,540)

    local function tmpFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size 
    
    self.bgLayer:setContentSize(size)
    self:show()

    local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),G_t4)
    titleLb:setPosition(ccp(size.width/2,size.height - 22.5))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    local fontSize = G_getLS(22,18)
    
    local titleTipLb=GetTTFLabelWrap(getlocal("hero_upgrade_useExpBook"),fontSize,CCSizeMake(size.width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleTipLb:setAnchorPoint(ccp(0,1))
    titleTipLb:setPosition(ccp(20,size.height - 65))
    dialogBg:addChild(titleTipLb)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(5, 5, 2, 2),function () do return end end)
    backSprie:setContentSize(CCSizeMake(size.width-16,300))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(size.width/2,titleTipLb:getPositionY()-titleTipLb:getContentSize().height-20)
    dialogBg:addChild(backSprie)


    -- local pids={"p446","p447","p448"}
    local p446Num = bagVoApi:getItemNumId(446)
    local p447Num = bagVoApi:getItemNumId(447)
    local p448Num = bagVoApi:getItemNumId(448)

    local totalGetExp = 0

    local rewards={p={{p446=p446Num,index=1},{p447=p447Num,index=2},{p448=p448Num,index=3}}}
    rewards=FormatItem(rewards)
    for k,v in pairs(rewards) do
        totalGetExp = totalGetExp + v.num * propCfg["p"..v.id].useGetHeroPoint
        local icon,scale=G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
        if icon and scale then
            icon:setTouchPriority(-(layerNum-1)*20-3)
            dialogBg:addChild(icon,2)
            icon:setPosition(size.width/2 - 120 +(k-1)*120, size.height/2)
        end 
    end

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        fontSize = 16
    end
    local totalGetLb=GetTTFLabel(getlocal("hero_upgrade_totolGetExp"),fontSize)
    totalGetLb:setAnchorPoint(ccp(0.5,0))
    totalGetLb:setPosition(ccp(size.width/2-30,120))
    dialogBg:addChild(totalGetLb)

    local totalGetExpLb = GetTTFLabel(totalGetExp,fontSize)
    totalGetExpLb:setAnchorPoint(ccp(0,0))
    totalGetExpLb:setPosition(ccp(totalGetLb:getPositionX()+totalGetLb:getContentSize().width*0.5,totalGetLb:getPositionY()))
    dialogBg:addChild(totalGetExpLb)
    totalGetExpLb:setColor(G_ColorGreenLine)
    --取消
    local function closeHandler()
         PlayEffect(audioCfg.mouseClick)
         self:close()
    end
    local cancleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",closeHandler,2,getlocal("cancel"),G_t5)
    local cancleMenu=CCMenu:createWithItem(cancleItem)
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(cancleMenu)

    --确定
    local function sureHandler()
      if heroVoApi:isHaveBookChangeExp() == true then
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.hero and sData.data.hero.exp then
                    heroVoApi:setExp(sData.data.hero.exp)
                end
                local idTb={446,447,448}
                for k,v in pairs(idTb) do
                  local num = bagVoApi:getItemNumId(v)
                  if num>0 then
                    bagVoApi:useItemNumId(v,num)
                  end
                end
                if successCallBack then
                  successCallBack()
                end
                closeHandler()
            end
        end
        local pids={"p446","p447","p448"}
        socketHelper:bookChangeExp(pids,callback)
      else
        print("没有经验书了~~~~")
        closeHandler()
      end
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("hero_upgrade_useAll"),G_t5)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu)


    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeHandler);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
end









function smallDialog:initTableViewRewardSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

        local function touchDialog()
          
        end

  self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    
    local backSprie=CCSprite:createWithSpriteFrameName("acChristmasFigth_black_bkg.png")
    backSprie:setPosition(ccp(size.width/2,size.height-60))
    dialogBg:addChild(backSprie)
    -- title="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local titleLb=GetTTFLabelWrap(title,25,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(getCenterPoint(backSprie))
    backSprie:addChild(titleLb)
    
    local tvWidth=size.width-60
    local tvHeight
    -- local tvHeight=570
    -- if isAutoHeight and isAutoHeight==true then
        tvHeight=size.height-230
    -- end
    -- local contentLb=GetTTFLabelWrap(content,28,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    -- local cellHeight=contentLb:getContentSize().height+300
    -- if cellHeight>2048 then
    --     cellHeight=2048
    -- end
    local cellHeight=140
    local cellWidth=tvWidth
    local colNum=3  --一行有几个
    local spaceW=150
    local cellNum=0
    if content and SizeOfTable(content)>0 then
        cellNum=math.ceil(SizeOfTable(content)/colNum)
    end

    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if content then
                for i=1,colNum do
                    local index=(idx)*3+i
                    local item=content[index]
                    if item then
                        local icon,scale=G_getItemIcon(item,100,true,layerNum)
                        if icon then
                            local px,py=cellWidth/2-spaceW+spaceW*(i-1),cellHeight/2
                            icon:setPosition(px,py)
                            icon:setTouchPriority(-(layerNum-1)*20-3)
                            icon:setIsSallow(false)
                            cell:addChild(icon,1)
                            local lb=GetTTFLabel("x"..item.num,25)
                            lb:setAnchorPoint(ccp(1,0))
                            lb:setPosition(ccp(icon:getContentSize().width-5,5))
                            icon:addChild(lb,1)
                            lb:setScale(1/scale)
                        end
                    end 
                end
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
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
    tableView:setTableViewTouchPriority(-(layerNum-1)*20-2)
    tableView:setPosition(ccp(60/2,130))
    self.bgLayer:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(120)
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,80))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
        touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
        local rect=CCSizeMake(640,G_VisibleSizeHeight)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(180)
        touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
        self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function smallDialog:showActivityReward(acName,acTitle,acReward,bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler)
    if acName==nil or acTitle==nil  or acReward==nil then
      do return end 
    end
   local st = tostring(acName)
   local uid = tonumber(acTitle)
   local zid = tonumber(acReward)
   local function tmpFunc()
      
    end
    local mbbd
    local rrect=CCRect(115, 15, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",rrect,tmpFunc)
    local dialogLayer=CCLayer:create()
    local bgLayer=dialogBg
    

    local delW = 50
    local bgWidth = G_VisibleSizeWidth - delW
    local b1=math.floor(math.floor(tonumber(string.sub(st,8))*4.1415))%3

    local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")

    local bgHeight = 10 + titleBg:getContentSize().height--10是标题下留的空隙
    

    local showRtb = {}

    local iconSize = 70 -- 图标大小（统一)
    local iconX = 100--图标左侧的空隙
    local numW = 180 -- 数量的宽度
    local iconToName = 20 -- 图标和文字之间的空间
    local NameToNum = 20 -- 图标和文字之间的空间

    local equipColorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}
    local b2=math.floor(tonumber(string.sub(st,7))%7)
    local awardTb={}
    for k,v in pairs(awardTb) do
      if v then
        local icon = G_getItemIcon(v,iconSize)
        icon:setAnchorPoint(ccp(0,0.5))
        local nameLb=GetTTFLabelWrap(v.name,25,CCSizeMake(bgWidth-iconX-iconSize-iconToName-numW-NameToNum,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))

        local numLb=GetTTFLabelWrap("x"..v.num,25,CCSizeMake(numW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        numLb:setAnchorPoint(ccp(0,0.5))

        if v.equipColor and equipColorTb[v.equipColor] then
            nameLb:setColor(equipColorTb[v.equipColor])
            numLb:setColor(equipColorTb[v.equipColor])
        end

        local addH = nameLb:getContentSize().height
        if  addH < iconSize then
          addH = iconSize
        end
        addH = addH + 20
        table.insert(showRtb,{icon,nameLb,numLb,addH})
        bgHeight = bgHeight + addH
      end
    end
    bgHeight = bgHeight + 10
    local b3=math.floor(tonumber(string.sub(st,6))%6)
    local bgSize=CCSize(bgWidth,bgHeight)
     bgLayer:setContentSize(bgSize)

    local titleY = bgLayer:getContentSize().height - titleBg:getContentSize().height/2
    titleBg:setPosition(bgWidth/2,titleY)
    bgLayer:addChild(titleBg)
    local tb={"4u5h","894n","g5h6","45","y5g4","6g5v","g45t","M4f55","5s6V","4646","g8M1","642","g7v0","11y7","647n","9J5g","j8m0","98f7","903n","146T","884n","f3M9","4gf6","9fa9","6699","Mg80","5g","fakp","8fja","0ak0","m2z35","t8j0","j9fa","4f67m","h9o0g","80j9","9f9j","902m","9hs8","6h8n","32m9","7z8","78j1","8"}

    local iconStartY = bgLayer:getContentSize().height - 10 - titleBg:getContentSize().height
    local b4=math.floor((uid*3.1415)%9)
    local line1 = CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
    line1:setScaleY(1.5)
    line1:setScaleX((bgWidth-80)/line1:getContentSize().width)
    line1:setPosition(bgWidth/2, iconStartY)
    bgLayer:addChild(line1)
    local b5=math.floor(uid%3)
    for k,v in pairs(showRtb) do
        local icon = tolua.cast(v[1],"CCSprite")
        local nameLb = tolua.cast(v[2],"CCLabelTTF")
        local numLb = tolua.cast(v[3],"CCLabelTTF")
        local addH = tonumber(v[4])
        icon:setPosition(iconX,iconStartY - addH/2)
        nameLb:setPosition(iconX+iconSize+iconToName,iconStartY - addH/2)
        numLb:setPosition(bgWidth-numW,iconStartY - addH/2)
        iconStartY = iconStartY - addH
        bgLayer:addChild(icon)
        bgLayer:addChild(nameLb)
        bgLayer:addChild(numLb)

        local line = CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
        line:setScaleY(1.5)
        line:setScaleX((bgWidth-80)/line:getContentSize().width)
        line:setPosition(bgWidth/2, iconStartY)
        bgLayer:addChild(line)
    end
    
    local title
    if titleStr then
       title = titleStr
    else
       title = getlocal("huode")
    end
     local b6=math.floor(uid%4)
    local titleLb=GetTTFLabel(title,28)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(bgWidth/2,titleY)
    local b7=math.floor((zid*5.57)%3)
    bgLayer:addChild(titleLb)

    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(bgWidth/lineTop:getContentSize().width)
    lineTop:setPosition(bgWidth/2, bgLayer:getContentSize().height)
    local b8=math.floor((zid*7.78))
    bgLayer:addChild(lineTop)


    local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineButtom:setScaleX(bgWidth/lineButtom:getContentSize().width)
    lineButtom:setPosition(bgWidth/2,0)
    local b9=math.floor((zid*8.35))
    bgLayer:addChild(lineButtom)
    local tb2={"9fj9","j4f6","64","gy6h","g5a5","a6m7","Grv2","6656","j7m5","8739","f9a06","589G","9af9","a4D6G","8J77","9jG5","9j67","8fi6","9a65","g64g","t6m3t","4zku8","9jf9","M8iy","0O0j","G26D","1iz5G","8839","0ag50","8fu9","8h9h","56","0o08"}
    
    local layerNum = 29

    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        -- self:close()
         local function realClose()
            base:playNextTip()
            return self:realClose()
        end
        local fc= CCCallFunc:create(realClose)
        local carray=CCArray:create()
        local scale1 = CCScaleTo:create(0.1,1,0.01)
        local scale2 = CCScaleTo:create(0.1,0.01,0.01)
        carray:addObject(scale1)
        carray:addObject(scale2)
        carray:addObject(fc)
        local seq=CCSequence:create(carray)
        bgLayer:runAction(seq)
    end
    local b10=math.floor(tonumber(string.sub(st,9))*3.5541)
    local b11=math.ceil(tonumber(string.sub(st,10))*1.5541)
    if b10%2==0 then
        b5=math.floor(uid%3)
        b2=7
    elseif b10%3==0 then
        b1=math.ceil(b1*b10%4)
    elseif b11<3  then
        b7=math.floor(b7*1.23123)
    elseif b11>3 and b11<8  then
        b7=math.floor(b7*5.12)
    else
        b8=math.ceil(b8*1.235)
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    local ttbb=tb[math.floor(math.floor(tonumber(string.sub(st,9)))%20)+1]
    mbbd= (b4*b1*b8+b3*b5)..ttbb..(b4*b5+b8)..(b2*b3*b8)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local ttbb2=tb2[math.floor(math.floor(tonumber(string.sub(st,9)))%30)+1]
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setPosition(ccp(0,0))
    dialogLayer:addChild(touchDialogBg)
    local ttbb3=tb2[math.floor(math.floor(tonumber(string.sub(st,8)))%30)+1]
    dialogLayer:setBSwallowsTouches(true)
    dialogLayer:addChild(bgLayer,1)
    dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    dialogLayer:setBSwallowsTouches(false)
    mbbd=mbbd..(b3*b4+b11*b1)..ttbb3..(b7*b5)..(b5+b11+b3)
    -- 显示滑动光效果
    local function showSlideLight()
        -- 顶部滑动光
        local lightUpSp = CCSprite:create("public/slideLight.jpg")
        if lightUpSp~=nil then
            -- 上部滑动光
            lightUpSp:setAnchorPoint(ccp(0.5,0.5))
            lightUpSp:setPosition(ccp(-lightUpSp:getContentSize().width/2,bgLayer:getContentSize().height))
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lightUpSp:setBlendFunc(blendFunc)
            bgLayer:addChild(lightUpSp,20000)
            -- 滑动动画
            local delayTime1 = CCDelayTime:create(0.2)
            local moveTo1 = CCMoveTo:create(0.5,ccp(G_VisibleSizeWidth+lightUpSp:getContentSize().width/2,lightUpSp:getPositionY()))
            local function removeUpFunc()
                if lightUpSp~=nil then
                    lightUpSp:removeFromParentAndCleanup(true)
                    lightUpSp = nil
                end
            end
            local removeSelf1 = CCCallFunc:create(removeUpFunc)
            local acArr1 = CCArray:create()
            acArr1:addObject(delayTime1)
            acArr1:addObject(moveTo1)
            acArr1:addObject(removeSelf1)
            local seq1 = CCSequence:create(acArr1)
            lightUpSp:runAction(seq1)
        end

        -- 底部滑动光
        local lightBottomSp = CCSprite:create("public/slideLight.jpg")
        if lightBottomSp~=nil then
            -- 底部滑动光
            lightBottomSp:setAnchorPoint(ccp(0.5,0.5))
            lightBottomSp:setPosition(ccp(bgLayer:getContentSize().width+lightBottomSp:getContentSize().width/2,0))
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lightBottomSp:setBlendFunc(blendFunc)
            -- 滑动动画
            local delayTime2 = CCDelayTime:create(0.2)
            local moveTo2 = CCMoveTo:create(0.5,ccp(-lightBottomSp:getContentSize().width/2,lightBottomSp:getPositionY()))
            local function removeBottomFunc()
                if lightBottomSp~=nil then
                    lightBottomSp:removeFromParentAndCleanup(true)
                    lightBottomSp = nil
                end
            end
            local removeSelf2 = CCCallFunc:create(removeBottomFunc)
            local acArr2 = CCArray:create()
            acArr2:addObject(delayTime2)
            acArr2:addObject(moveTo2)
            acArr2:addObject(removeSelf2)
            local seq2 = CCSequence:create(acArr2)
            lightBottomSp:runAction(seq2)
        end
    end
    mbbd= mbbd..ttbb2..(b1+b2+20+b4+10+b7)..(b5*b3+b7*b1)..(b2*b3*b6*b7+b9)
    return mbbd
end


-- 多选一礼包选择面板
function smallDialog:showMutilSelectOnePropDialog(propId,mutiProp,layerNum,title,callback,useNum)
    local allPropData = FormatItem(mutiProp,nil,true) -- 格式化所有道具
    local tb1=allPropData[1]
    if tb1.type=="alienArms" then
      if base.alienArmsSwitch==0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),30)
        do return end
      end
      local permitLevel = alienArmsVoApi:getPermitLevel()
      if playerVoApi:getPlayerLevel() < permitLevel then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{permitLevel}),30)
        do return end
      end
    end
    local sd=smallDialog:new()
    function callfun(numTb)
        sd:initMutilSelectOnePropDialog(propId,mutiProp,layerNum,title,callback,useNum,numTb)
    end
    G_getModuleNumByItemId(allPropData,callfun)
    return sd
end

function smallDialog:initMutilSelectOnePropDialog(propId,mutiProp,layerNum,title,callback,useNum,numTb)

    if useNum == nil then
      useNum = 1
    end

    self.isTouch=false
    self.isUseAmi=isuseami

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60 , 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540,750)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function close()
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)


    local function touchDialog()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local fontS = 24
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontS = 18
    end
    -- 标题
    if title then
        local titleLb=GetTTFLabelWrap(title,fontS,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-25))
        dialogBg:addChild(titleLb)
    end

    local tableView 
    local isMoved=false
    local cellWidth=self.bgSize.width-10 -- 一行的宽度
    local cellHeight=G_getLS(145,188.5) -- 一行的高度
    local defaultSelectIdx = 0 -- 默认选择第几个
    local checkBtnList = {} -- 所有checkbox按钮
    local allPropData = FormatItem(mutiProp,nil,true) -- 格式化所有道具
    local propNum = SizeOfTable(allPropData) -- 可以选择的数量
    local propData -- 单个道具数据
    local selectIdx = defaultSelectIdx -- 选择的道具
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return propNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIndex = idx+1 -- 从1开始
            propData = allPropData[cellIndex]
            if propData then
                -- 选择处理
                local function selectHandler()
                    if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                        do return end
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local checkBoxSp
                    local frame
                    for k,v in pairs(checkBtnList) do
                        if k==cellIndex then
                            checkBoxSp = tolua.cast(checkBtnList[k],"CCSprite")
                            if checkBoxSp then
                                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("common_select1.png")
                                if frame then
                                    checkBoxSp:setDisplayFrame(frame)
                                end
                            end
                            selectIdx = cellIndex
                        else
                            checkBoxSp = tolua.cast(checkBtnList[k],"CCSprite")
                            if checkBoxSp then
                                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("common_select2.png")
                                if frame then
                                    checkBoxSp:setDisplayFrame(frame)
                                end
                            end
                        end
                    end
                end

                local cellBgSp = LuaCCSprite:createWithSpriteFrameName("newSmalldialog_panel.png",selectHandler)
                -- cellBgSp:setScaleX(0.95)
                cellBgSp:setScaleY(G_getLS(1,1.3))
                cellBgSp:setPosition(ccp(cellWidth/2,cellHeight/2))
                cellBgSp:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(cellBgSp,1)

                local checkBoxSp 
                if cellIndex==defaultSelectIdx then
                    checkBoxSp = CCSprite:createWithSpriteFrameName("common_select1.png")
                else
                    checkBoxSp = CCSprite:createWithSpriteFrameName("common_select2.png")
                end
                checkBoxSp:setPosition(ccp(35,cellHeight/2))
                cell:addChild(checkBoxSp,2)
                -- 存储，用于更改状态
                checkBtnList[cellIndex]=checkBoxSp

                -- 物品图标
                local iconSp
                if propData.type=="h" then
                    if propData.eType=="h" then
                        iconSp = heroVoApi:getHeroIcon(propData.key)
                    else
                        iconSp = heroVoApi:getHeroIcon(propData.key)
                    end
                    iconSp:setScale(100/iconSp:getContentSize().width)
                elseif propData.type=="se2" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.superEquipSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="aw" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.alienWeaponSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="am" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.armor==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="o" then -- 舰队
                    if propData.pic then
                        iconSp = CCSprite:createWithSpriteFrameName(propData.pic)
                        iconSp:setScale(100/iconSp:getContentSize().width)
                    end
                elseif propData.type=="aj" then -- 异星宝石
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.alienWeaponSwitch==1 and base.alienStoneSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="pl" then --空中打击系统
                    iconSp = planeVoApi:getSkillIcon(propData.key,100)
                elseif propData.type=="ten" or propData.type=="tenderTech" then -- 超时空补给舰
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.tenderSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="badge" then--指挥官徽章
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.medalSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type=="alienArms" then-- 异星战略
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.alienTowerSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                -- 每次加新的宝箱，都需要处理一下
                elseif propData.type=="boatskin" or propData.type=="adj" or propData.type=="wardirect" or propData.type=="elite" or propData.type=="at" or propData.type== "mecha" or propData.type== "shiparc" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if propData.type=="boatskin" and base.boatSkinSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                    if propData.type=="adj" and base.adjSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                    if propData.type=="wardirect" and base.warDirectorSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                    if propData.type=="at" and base.AITroopsSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "tac" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.tacticalSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "overload" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.plane == 1 and base.plane2 == 1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "minister" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if heroMinisterVoApi:isOpen() then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "airs" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if warAirShipVoApi:checkSysOpen(false) == true then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "r" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if base.alien==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "aum" or propData.type == "warTech" or propData.type == "drt" or propData.type == "lhgf" or propData.type == "relic" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    if propData.type == "aum" and base.armyUniformSwitch==1 then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                    if propData.type == "warTech" and warTechVoApi:checkSwitchOpen() then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                    if propData.type == "drt" and dockRefitVoApi:checkSwitch() == true and buildingVoApi:checkDiKuOpen() == true then
                        iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    end
                elseif propData.type == "dmt" then
                    local function checkIsScrollFunc()
                        if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==true then
                            return false
                        end
                    end
                    if propData.eType == "d" then
                        iconSp = dormitoryVoApi:getFurnInBook(propData.key,checkIsScrollFunc)
                    else
                        iconSp = G_getItemIcon(propData,100,true,layerNum,checkIsScrollFunc)
                    end
                else
                    iconSp = bagVoApi:getItemIcon(propData.key)
                end
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(66+G_getW(iconSp)*0.5,cellHeight/2+5)
                cell:addChild(iconSp,2)

                local nameStr = propData.name
                if propData.num and propData.num>0 and propData.type~="se2" then
                    nameStr = nameStr.."x"..(propData.num * useNum)
                end
                if propData.desc=="" then
                    nameStr = propData.name
                end
                -- 物品名称
                local nameLb = GetTTFLabelWrap(nameStr,G_getLS(20,18),CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0,0.5))
                nameLb:setPosition(ccp(iconSp:getPositionX()+50+5, G_getLS(cellHeight/2+50, cellHeight-30)))
                nameLb:setColor(ccc3(183,247,255))
                cell:addChild(nameLb,2)

                -- 拥有数量
                local numLbY = G_getLS(cellHeight/2+20, G_getPy(nameLb)-30)
                if propId == "p6900" then
                    numLbY = G_getLS(numLbY, cellHeight/2) 
                end
                local numLb = GetTTFLabelWrap(getlocal("youhua_useHase",{numTb[idx+1]}),18,CCSizeMake(cellWidth-260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setPosition(ccp(iconSp:getPositionX()+50+5,numLbY))
                numLb:setColor(ccc3(102,220,107))
                cell:addChild(numLb,2)

                if propData.type == "elite" and eliteShipVoApi:isOpen() == false then
                    numLb:setVisible(false)
                end

                local descStr
                local descFontSize = G_getLS(18,16)
                if propData.type=="se2" or propData.type=="aj" then
                    descStr = "x"..propData.num
                elseif propData.type=="aw" then
                    descStr = propData.desc
                    descFontSize = descFontSize - 2
                elseif propData.type=="h" then
                    if propData.eType=="s" then
                        local cfg = heroListCfg["h"..propData.id]
                        descStr = getlocal("hero_virtual_desc",{cfg.fusion.soul[propData.key],getlocal(cfg.heroName)})
                    end
                elseif propData.type=="am" and propData.key~="exp" then
                    descStr = propData.desc
                elseif propData.type=="pl" then --空中打击系统
                    descStr = propData.desc
                elseif propData.type=="badge" and propData.eType == "mf" then--指挥官徽章
                    descStr = propData.desc
                elseif propData.type=="adj" then
                    descStr=heroAdjutantVoApi:getAdjutantDesc(propData.key, 1)
                -- elseif propData.type=="dmt" then
                --     if propData.eType=="d" then
                --         descStr = getlocal("dormitory_"..propData.key.."_desc")
                --     elseif propData.eType == "f" then
                --         local cfg1 = dormitoryVoApi:getFragCfgById(propData.key)
                --         descStr = getlocal("dormitory_frag_desc",{cfg1.need,getlocal("dormitory_"..cfg1.targetID.."_name")})
                --     else
                --         descStr = propData.desc
                --     end
                else
                    descStr = getlocal(propData.desc,propData.descParam or {})
                end
                if descStr and descStr=="" then
                    descStr = "x"..propData.num
                end
                -- 物品描述 或 数量
                local descLb = GetTTFLabelWrap(descStr,descFontSize,CCSizeMake(325,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                descLb:setAnchorPoint(ccp(0,0.5))
                descLb:setPosition(nameLb:getPositionX(),G_getLS(cellHeight/2-30, 66))
                cell:addChild(descLb,2)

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
    local tvY = 115
    local tvH = self.bgSize.height-170

    local cellWidth=self.bgLayer:getContentSize().width-40
    local hd=LuaEventHandler:createHandler(tvCallBack)
    tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-10,self.bgSize.height-170),nil)
    tableView:setTableViewTouchPriority(-(layerNum-1)*20-4)
    tableView:setPosition(ccp(5,tvY))
    tableView:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tableView,1)

    -- 打开礼包按钮
    local function selectOkHandler()
        local function useMutiCallBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData.data.reward then
                    -- 刷新内政官相关的道具数据
                    if allPropData[selectIdx].type == "minister" then
                        heroMinisterVoApi:getInitData()
                    end

                    -- ai部队相关的刷新
                    if AITroopsFleetVoApi:isOpen()==1 and allPropData[selectIdx].type == "at" then
                        local subKey=string.sub(allPropData[selectIdx].key,1,1)
                        if subKey=="a" then
                            local function realSwitchSubTab(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true and sData.data then
                                    AITroopsFleetVoApi:updateVo(sData.data)
                                end
                            end
                            socketHelper:aitroop_init(realSwitchSubTab)
                        end
                    end

                    local award=FormatItem(sData.data.reward) or {}
                    for k, v in pairs(award) do
                        if v.type == "lhgf" or v.type == "shiparc" or v.type == "warTech" then
                            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                        end
                    end
                    G_showRewardTip(award,true)
                end
                -- local reward = {allPropData[selectIdx]}
                
                self:close()
                if callback then
                    callback()
                end
            end
        end
        socketHelper:useMutiSelectOneProp(RemoveFirstChar(propId),allPropData[selectIdx].key,allPropData[selectIdx].num,useMutiCallBack,useNum)
    end
    local function confirmSelect()
        if selectIdx>0 then
            if allPropData[selectIdx]==nil then
                do return end
            end
            local costName = getlocal(propCfg[propId].name)
            local getName = allPropData[selectIdx].name.."x"..(allPropData[selectIdx].num * useNum)
            if useNum > 1 then
              smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selectOkHandler,getlocal("dialog_title_prompt"),getlocal("selectMore_reward_prop_prompt",{useNum,costName,getName}),nil,layerNum+1)
            else
              smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selectOkHandler,getlocal("dialog_title_prompt"),getlocal("select_reward_prop_prompt",{costName,getName}),nil,layerNum+1)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("select_reward_prop_null_prompt"),28)
        end
    end
    local okBtnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",confirmSelect,nil,getlocal("select_reward_prop_btn"),G_getLS(20,18))
    okBtnItem:setAnchorPoint(ccp(0.5,0.5))
    local okBtn = CCMenu:createWithItem(okBtnItem)
    okBtn:setTouchPriority(-(layerNum-1)*20-6)
    okBtn:setPosition(ccp(self.bgSize.width/2-okBtnItem:getContentSize().width/2-40,okBtnItem:getContentSize().height/2+35))
    self.bgLayer:addChild(okBtn,1)

    -- 取消、关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",close,nil,getlocal("cancel"),G_getLS(20,18))
    closeBtnItem:setAnchorPoint(ccp(0.5,0.5))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.bgSize.width/2+closeBtnItem:getContentSize().width/2+40,closeBtnItem:getContentSize().height/2+35))
    self.bgLayer:addChild(self.closeBtn,1)

    -- local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(10, 10, 1, 1),function()end)
    -- bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width-10,110))
    -- bottomforbidSp:setTouchPriority(-(layerNum-1)*20-5)
    -- bottomforbidSp:setAnchorPoint(ccp(0,0))
    -- bottomforbidSp:setPosition(ccp(0,0))
    -- self.bgLayer:addChild(bottomforbidSp)
    -- bottomforbidSp:setVisible(false)

    -- 防止点穿
    local topforbidSp=G_addScale9Sp(self.bgLayer, ccp(0, tvY + tvH), "panelItemBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width-10, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=layerNum, opacity=0, touchNum=5})
    local bottomforbidSp=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "panelItemBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width-10, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=layerNum, opacity=0, touchNum=5})

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end




--新的奖励显示显示格式,上面显示一句话,中间显示可获得的奖励（奖励格式为左侧图标，右上名字，右下道具数量，数量支持区间显示），下面是按钮（可有可无）
function smallDialog:showRewardDialogNew(bgSrc,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,btnText,callback,notEnabled)
      local sd=smallDialog:new()
      sd:initRewardDialogNew(bgSrc,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,btnText,callback,notEnabled)
      return sd
end

function smallDialog:initRewardDialogNew(bgSrc,inRect,isuseami,layerNum,textTab,textSize,itemTab,textColorTab,btnText,callback,notEnabled)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local bgWidth = G_VisibleSizeWidth - 80
    local bgHeight=0--弹框高度（根据内容计算）

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    if btnText and btnText ~= "" then
        bgHeight = 120--按钮所占高度
        local function btnClick()
            if callback then
              callback()
            else
              PlayEffect(audioCfg.mouseClick)
              self:close()
            end
        end
        local theItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnClick,101,btnText,25)
        local theMenu=CCMenu:createWithItem(theItem)
        theMenu:setPosition(ccp(bgWidth/2,bgHeight/2))
        theMenu:setTouchPriority(-(layerNum-1)*20-3)
        self.bgLayer:addChild(theMenu)
        if notEnabled and notEnabled == true then
           theItem:setEnabled(false)
        end
    else
      bgHeight = 40
    end

    local tv
    if itemTab and SizeOfTable(itemTab) > 0 then
      local iconSize = 80
      local iconSpace = iconSize + 10
      local iconX = 20
      if SizeOfTable(itemTab) > 4 then
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(itemTab)
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(bgWidth,iconSpace)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()                    
                    local iconY = iconSpace/2
                    local v = itemTab[idx + 1]
                    if v and v.name and v.num then 
                        local icon = G_getItemIcon(v,80,nil,layerNum + 1,nil,nil,nil,nil,nil,nil,80)
                        icon:setAnchorPoint(ccp(0,0.5))
                        icon:setPosition(ccp(iconX,iconY))
                        cell:addChild(icon)
                        if v.isF then
                          G_addRectFlicker(icon,1.4,1.4)
                        end

                        local nameLable = GetTTFLabel(v.name,textSize)
                        nameLable:setAnchorPoint(ccp(0,0.5))
                        nameLable:setPosition(ccp(iconX+90,iconY + 20))
                        cell:addChild(nameLable)

                        local numStr
                        if type(v.num) == "number" then
                          numStr = " x "..v.num
                        elseif type(v.num) == "string" then
                          numStr = v.num
                        end
                        local numLable = GetTTFLabel(numStr,textSize)
                        numLable:setAnchorPoint(ccp(0,0.5))
                        numLable:setPosition(ccp(iconX+90,iconY - 20))
                        cell:addChild(numLable)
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
        local hd=LuaEventHandler:createHandler(tvCallBack)
        tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,430),nil)
        tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        tv:setPosition(ccp(0,bgHeight))
        self.bgLayer:addChild(tv,2)
        tv:setMaxDisToBottomOrTop(120)

        bgHeight = bgHeight + 440--奖励tv高度
      else
        local iconY = bgHeight + iconSpace/2
        for k,v in pairs(itemTab) do
            if v and v.pic and v.name and v.num then 
                local icon = G_getItemIcon(v,iconSize,nil,layerNum + 1,nil,nil,nil,nil,nil,nil,80)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(iconX,iconY))
                self.bgLayer:addChild(icon)
                if v.isF then
                  G_addRectFlicker(icon,1.4,1.4)
                end

                local nameLable = GetTTFLabel(v.name,textSize)
                nameLable:setAnchorPoint(ccp(0,0.5))
                nameLable:setPosition(ccp(iconX+90,iconY + 20))
                self.bgLayer:addChild(nameLable)

                local numStr
                if type(v.num) == "number" then
                  numStr = " x "..v.num
                elseif type(v.num) == "string" then
                  numStr = v.num
                end
                local numLable = GetTTFLabel(numStr,textSize)
                numLable:setAnchorPoint(ccp(0,0.5))
                numLable:setPosition(ccp(iconX+90,iconY - 20))
                self.bgLayer:addChild(numLable)

                iconY = iconY + iconSpace
            end
        end
        bgHeight = bgHeight + SizeOfTable(itemTab)*iconSpace--奖励内容高度
      end
    end
    
    for k,v in pairs(textTab) do  
        local lable = GetTTFLabelWrap(v,textSize,CCSize(bgWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        bgHeight = bgHeight+lable:getContentSize().height + 10--描述文字高度
        lable:setAnchorPoint(ccp(0,1))
        lable:setPosition(ccp(20,bgHeight))
        self.bgLayer:addChild(lable)
        
        if textColorTab and textColorTab[k] then
            lable:setColor(textColorTab[k])
        else
            lable:setColor(G_ColorWhite)   
        end
    end 

    self.bgSize=CCSizeMake(bgWidth,bgHeight+30)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchDialog()
      if tv==nil  or (tv and  tv:getScrollEnable()==true and tv:getIsScrolled()==false) then
          PlayEffect(audioCfg.mouseClick)
          self:close()
      end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end


function smallDialog:showTroopsDetailDialog(bgSrc,size,inRect,isuseami,layerNum,title,tankTb)
      local sd=smallDialog:new()
      local dialog=sd:initTroopsDetailDialog(bgSrc,size,inRect,isuseami,layerNum,title,tankTb)
      return sd
end
function smallDialog:initTroopsDetailDialog(bgSrc,size,inRect,isuseami,layerNum,title,tankTb)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if title then
        local titleSize=40
        local posX=self.bgSize.width/2
        if G_getCurChoseLanguage()=="ru" then
            titleSize=28
            posX=posX-30
        end
        local titleLb=GetTTFLabel(title,titleSize)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    local itemTb={{},{},{},{},{},{}}
    if tankTb then
      for k,v in pairs(tankTb) do
        if v and SizeOfTable(v)>0 then
          local type="o"
          local name,pic,desc,id,noUseIdx,eType,equipId=getItem(v[1],type)
          local num=tonumber(v[2])
          itemTb[k]={name=name,num=num,pic=pic,desc=desc,id=id,type=type,key=v[1],eType=eType,equipId=equipId}
        end
      end
    end

    for k,v in pairs(itemTb) do
        local posX
        local posY
        posX=390-(math.ceil(k/3)-1)*250
        posY=size.height-(((k-1)%3)*160+120) - 30

        local bgSp=CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
        bgSp:setScale(100/bgSp:getContentSize().width)
        bgSp:setPosition(ccp(posX,posY))
        dialogBg:addChild(bgSp)
        
        if v and SizeOfTable(v)>0 then
            local icon,iconScale=G_getItemIcon(v,100,false)
            local name=v.name or ""
            local num=tonumber(v.num) or 0
            if icon then
                icon:setPosition(ccp(posX,posY))
                dialogBg:addChild(icon)

                local str=(name)
                if idx~=1 then
                    str=str.."("..tostring(num)..")"
                end
                local nameLb=GetTTFLabelWrap(str,22,CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(ccp(posX,posY-75))
                dialogBg:addChild(nameLb)
            end
        end
    end


    --确定
    local function sureHandler()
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
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu)


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:showSelectNumDialog(bgSrc,size,inRect,isuseami,layerNum,title,defaultNum,selectNumMax,tipStr,callback)
      local sd=smallDialog:new()
      local dialog=sd:initSelectNumDialog(bgSrc,size,inRect,isuseami,layerNum,title,defaultNum,selectNumMax,tipStr,callback)
      return sd
end
function smallDialog:initSelectNumDialog(bgSrc,size,inRect,isuseami,layerNum,title,defaultNum,selectNumMax,tipStr,callback)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    -- 选择的数量
    local selectNum = defaultNum

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
    self.closeBtnItem = closeBtnItem
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(- (layerNum - 1) * 20 - 4)
    self.closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setColor(G_ColorWhite)
    titleLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 22.5))
    dialogBg:addChild(titleLb)


    -- 真实高度
    local realHeight = 80+20  -- 80是标题区域  20是空行

    -- 赠送数量提示文字
    local sendNumDescLb = GetTTFLabelWrap(tipStr,26,CCSizeMake(self.bgSize.width-110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    sendNumDescLb:setAnchorPoint(ccp(0.5,1))
    sendNumDescLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-realHeight))
    self.bgLayer:addChild(sendNumDescLb,1)

    realHeight = realHeight + sendNumDescLb:getContentSize().height

    -- 数量背景
    local numLbBg = CCSprite:createWithSpriteFrameName("newUI_numBkg.png")
    numLbBg:setAnchorPoint(ccp(0,1))
    numLbBg:setPosition(ccp(self.bgSize.width/2-64,sendNumDescLb:getPositionY()-sendNumDescLb:getContentSize().height-25))
    self.bgLayer:addChild(numLbBg,1)

    realHeight = realHeight + numLbBg:getContentSize().height + 25

    -- 选择的数量
    local m_numLb=GetTTFLabel(" ",26)
    m_numLb:setAnchorPoint(ccp(0.5,0.5))
    m_numLb:setPosition(getCenterPoint(numLbBg))
    numLbBg:addChild(m_numLb,2)

    -- 滑动条触摸
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if m_numLb and count then
            m_numLb:setString(count)
            selectNum = count
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)
    slider:setMaximumValue(selectNumMax)
    slider:setValue(defaultNum)
    slider:setPosition(ccp(self.bgSize.width/2,numLbBg:getPositionY()-numLbBg:getContentSize().height-spBg:getContentSize().height/2-10))
    slider:setTag(99)
    self.bgLayer:addChild(slider,2)
    m_numLb:setString(math.floor(slider:getValue()))

    realHeight = realHeight + spBg:getContentSize().height + 10

    local function touchAdd()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        slider:setValue(slider:getValue()+1)
        selectNum = math.floor(slider:getValue())
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1)
            selectNum = math.floor(slider:getValue())
        end
    end
    
    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(slider:getPositionX()+spBg:getContentSize().width/2+55,slider:getPositionY()))
    self.bgLayer:addChild(addSp,1)
    addSp:setTouchPriority(-(layerNum-1)*20-2)
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(slider:getPositionX()-spBg:getContentSize().width/2-55,slider:getPositionY()))
    self.bgLayer:addChild(minusSp,1)
    minusSp:setTouchPriority(-(layerNum-1)*20-2)

    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback(selectNum)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,slider:getPositionY()-spBg:getContentSize().height-sureItem:getContentSize().height/2))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu)

    realHeight = realHeight + sureItem:getContentSize().height + 50

    -- 如果真实高度大于预设高度
    if realHeight>self.bgSize.height then
        local posYDiff = realHeight-self.bgSize.height
        self.bgSize = CCSizeMake(self.bgSize.width,realHeight)
        self.bgLayer:setContentSize(self.bgSize)
        -- 高度变化，y坐标向上移动变化差量
        titleLb:setPosition(ccp(titleLb:getPositionX(),titleLb:getPositionY()+posYDiff))
        self.closeBtn:setPosition(ccp(self.closeBtn:getPositionX(),self.closeBtn:getPositionY()+posYDiff))
        sendNumDescLb:setPosition(ccp(sendNumDescLb:getPositionX(),sendNumDescLb:getPositionY()+posYDiff))
        numLbBg:setPosition(ccp(numLbBg:getPositionX(),numLbBg:getPositionY()+posYDiff))
        m_numLb:setPosition(ccp(m_numLb:getPositionX(),m_numLb:getPositionY()+posYDiff))
        slider:setPosition(ccp(slider:getPositionX(),slider:getPositionY()+posYDiff))
        addSp:setPosition(ccp(addSp:getPositionX(),addSp:getPositionY()+posYDiff))
        minusSp:setPosition(ccp(minusSp:getPositionX(),minusSp:getPositionY()+posYDiff))
        sureMenu:setPosition(ccp(sureMenu:getPositionX(),sureMenu:getPositionY()+posYDiff))
    end

    self:show()

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:showSendRedBagOkDialog(bgSrc,size,inRect,isuseami,layerNum,title,requestData,resultData)
      local sd=smallDialog:new()
      local dialog=sd:initSendRedBagOkDialog(bgSrc,size,inRect,isuseami,layerNum,title,requestData,resultData)
      return sd
end
function smallDialog:initSendRedBagOkDialog(bgSrc,size,inRect,isuseami,layerNum,title,requestData,resultData)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleSize=40
    local posX=self.bgSize.width/2
    if G_getCurChoseLanguage()=="ru" then
        titleSize=28
        posX=posX-30
    end
    local titleLb=GetTTFLabel(title,titleSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-23))
    dialogBg:addChild(titleLb)

    -- 真实高度
    local realHeight = 80+20  -- 80是标题区域  20是空行
    -- 赠送成功的红包总数
    local redBagOkNum = 0
    -- 赠送失败的红包总数
    local redBagLoseNum = 0
    -- 完全赠送成功的好友总数
    local friendOkNum = 0
    -- 有失败赠送的好友总数
    local friendLoseNum = 0
    -- 玩家列表
    local userList = {}
    if resultData then
        for k,v in pairs(resultData) do
            if requestData[k] then
                v = tonumber(v)
                -- 玩家数据
                local userData = {nickname=requestData[k].nickname,num=v}
                -- 没有失败，完全赠送成功
                if v==requestData[k].num then
                    userData.isOk = true
                else
                    userData.isOk = false
                end
                if requestData[k].num>0 then
                    redBagOkNum = redBagOkNum + v
                    friendOkNum = friendOkNum + 1
                end
                -- 完全赠送成功
                if userData.isOk==false then
                    -- 赠送失败的数量记录
                    redBagLoseNum = redBagLoseNum + (requestData[k].num-v)
                    friendLoseNum = friendLoseNum + 1
                end
                table.insert(userList,userData)
            end
        end
    end
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    -- 赠送数量提示文字
    local sendNumDescLb = GetTTFLabelWrap(getlocal("send_red_bag_ok_prompt_1",{redBagOkNum,friendOkNum}),fontSize,CCSizeMake(self.bgSize.width-110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    sendNumDescLb:setAnchorPoint(ccp(0.5,1))
    sendNumDescLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-realHeight))
    sendNumDescLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(sendNumDescLb,1)

    realHeight = realHeight + sendNumDescLb:getContentSize().height

    local sendLoseDescLb
    if friendLoseNum>0 then
        -- 赠送失败提示文字
        sendLoseDescLb = GetTTFLabelWrap(getlocal("send_red_bag_ok_prompt_2",{friendLoseNum,redBagLoseNum}),fontSize,CCSizeMake(self.bgSize.width-110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        sendLoseDescLb:setAnchorPoint(ccp(0.5,1))
        sendLoseDescLb:setPosition(ccp(self.bgSize.width/2,sendNumDescLb:getPositionY()-sendNumDescLb:getContentSize().height-20))
        self.bgLayer:addChild(sendLoseDescLb,1)

        realHeight = realHeight + sendLoseDescLb:getContentSize().height + 20
    end

    -- tableview的背景
    local tvBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("double_color_bg.png",CCRect(11,53,2,2),function()end)
    tvBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,200+42))
    tvBgSp:setAnchorPoint(ccp(0.5,1))
    if sendLoseDescLb then
        tvBgSp:setPosition(ccp(self.bgSize.width/2,sendLoseDescLb:getPositionY()-sendLoseDescLb:getContentSize().height-20))
    else
        tvBgSp:setPosition(ccp(self.bgSize.width/2,sendNumDescLb:getPositionY()-sendNumDescLb:getContentSize().height-20))
    end
    self.bgLayer:addChild(tvBgSp,1)

    realHeight = realHeight + tvBgSp:getContentSize().height + 20

    -- 列名 好友
    local friendLb = GetTTFLabelWrap(getlocal("friend_title"),fontSize,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    friendLb:setAnchorPoint(ccp(0.5,0.5))
    friendLb:setPosition(ccp(120,tvBgSp:getContentSize().height-21))
    friendLb:setColor(G_ColorYellowPro)
    tvBgSp:addChild(friendLb,1)

    -- 列名 数量
    local numberLb = GetTTFLabelWrap(getlocal("num"),fontSize,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    numberLb:setAnchorPoint(ccp(0.5,0.5))
    numberLb:setPosition(ccp(tvBgSp:getContentSize().width-120,friendLb:getPositionY()))
    numberLb:setColor(G_ColorYellowPro)
    tvBgSp:addChild(numberLb,1)

    -- 好友总数
    local friendNum = #userList
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return friendNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(tvBgSp:getContentSize().width-10,40)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local friendData = userList[idx+1]
            -- 好友昵称
            local friendNameLb = GetTTFLabelWrap(friendData.nickname,fontSize-2,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            friendNameLb:setAnchorPoint(ccp(0.5,0.5))
            friendNameLb:setPosition(ccp(120,20))
            cell:addChild(friendNameLb,1)

            -- 数量
            local numberLb = GetTTFLabelWrap(friendData.num,fontSize-2,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            numberLb:setAnchorPoint(ccp(0.5,0.5))
            numberLb:setPosition(ccp(tvBgSp:getContentSize().width-10-120,20))
            cell:addChild(numberLb,1)

            -- 有失败
            if friendData.isOk==false then
                friendNameLb:setColor(G_ColorRed)
                numberLb:setColor(G_ColorRed)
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
    local hd=LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBgSp:getContentSize().width-10,200),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    tv:setPosition(ccp(5,0))
    tv:setMaxDisToBottomOrTop(120)
    tvBgSp:addChild(tv,1)

    --确定
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback(selectNum)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,tvBgSp:getPositionY()-tvBgSp:getContentSize().height-sureItem:getContentSize().height/2-25))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu)

    realHeight = realHeight + sureItem:getContentSize().height + 55

    -- 如果真实高度大于预设高度
    if realHeight>self.bgSize.height then
        local posYDiff = realHeight-self.bgSize.height
        self.bgSize = CCSizeMake(self.bgSize.width,realHeight)
        self.bgLayer:setContentSize(self.bgSize)
        -- 高度变化，y坐标向上移动变化差量
        titleLb:setPosition(ccp(titleLb:getPositionX(),titleLb:getPositionY()+posYDiff))
        self.closeBtn:setPosition(ccp(self.closeBtn:getPositionX(),self.closeBtn:getPositionY()+posYDiff))
        sendNumDescLb:setPosition(ccp(sendNumDescLb:getPositionX(),sendNumDescLb:getPositionY()+posYDiff))
        if sendLoseDescLb then
            sendLoseDescLb:setPosition(ccp(sendLoseDescLb:getPositionX(),sendLoseDescLb:getPositionY()+posYDiff))
        end
        tvBgSp:setPosition(ccp(tvBgSp:getPositionX(),tvBgSp:getPositionY()+posYDiff))
        sureMenu:setPosition(ccp(sureMenu:getPositionX(),sureMenu:getPositionY()+posYDiff))
    end

    self:show()

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end
function smallDialog:showAlienWeaponTradeTaskDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
      local sd=smallDialog:new()
      local dialog=sd:initAlienWeaponTradeTaskDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
      return sd
end
function smallDialog:initAlienWeaponTradeTaskDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
    self.isTouch=nil
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 580)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    self.type = "alienWeaponTradeTask"
    self.refreshData = {}
    self.refreshData.tradeInfo = tradeInfo
    base:addNeedRefresh(self) -- 加入刷新队列

    -- self:addCommonBlueBg(dialogBg,self.bgSize)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if title then
        local titleLb=GetTTFLabel(title,22)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(size.width*0.5,self.bgSize.height-titleLb:getContentSize().height/2-10))
        dialogBg:addChild(titleLb)
    end

    -- 任务全部时间
    local taskTotalTime = alienWeaponTradeVoApi:getTime()
    -- 护航舰队状态
    local tradeState = alienWeaponTradeVoApi:getTradeState(tradeInfo)

    local startPosY = size.height - 125
    -- 任务状态
    if tradeState==1 then
        startPosY = size.height - 105
        local stateDesc = GetTTFLabel(getlocal("alienWeapon_trade_protect_doing"),23)
        stateDesc:setAnchorPoint(ccp(0.5,1))
        stateDesc:setPosition(ccp(size.width/2,startPosY))
        stateDesc:setColor(G_ColorBlue)
        dialogBg:addChild(stateDesc,1)
        startPosY = startPosY - 55
    end

    local taskTimeStr = getlocal("task")..getlocal("alliance_event_time")
    local taskRewardStr = getlocal("task")..getlocal("award")
    if G_getCurChoseLanguage()=="ru" then
        taskTimeStr = getlocal("alliance_event_time")
        taskRewardStr = getlocal("award")
    end
    if tradeState==1 then
        protectTimeStr = getlocal("task")..getlocal("activity_shareHappiness_sub2_time")
    end

    local taskTimeLb = GetTTFLabel(taskTimeStr,25)
    taskTimeLb:setAnchorPoint(ccp(0,0.5))
    taskTimeLb:setPosition(ccp(30,startPosY))
    taskTimeLb:setColor(G_ColorYellowPro)
    dialogBg:addChild(taskTimeLb,1)

    local timeSp = CCSprite:createWithSpriteFrameName("IconTime.png")
    timeSp:setAnchorPoint(ccp(0,0.5))
    timeSp:setPosition(ccp(30,taskTimeLb:getPositionY()-45))
    dialogBg:addChild(timeSp,1)

    local showTime = 0
    if tradeState==0 then
        showTime = taskTotalTime
    elseif tradeState==1 then
        showTime = tradeInfo.et-base.serverTime
    end
    self.refreshData.leftTimeLb = GetTTFLabel(GetTimeStrForFleetSlot(showTime),25)
    self.refreshData.leftTimeLb:setAnchorPoint(ccp(0,0.5))
    self.refreshData.leftTimeLb:setPosition(ccp(timeSp:getPositionX()+timeSp:getContentSize().width+6,timeSp:getPositionY()))
    dialogBg:addChild(self.refreshData.leftTimeLb,1)

    -- -- tv的背景
    -- local rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
    -- rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,210))
    -- rewardBgSp:setAnchorPoint(ccp(0,1))
    -- rewardBgSp:setPosition(ccp(20,self.refreshData.leftTimeLb:getPositionY()-40))
    -- dialogBg:addChild(rewardBgSp,1)

    -- local taskRewardLb = GetTTFLabel(taskRewardStr,25)
    -- taskRewardLb:setAnchorPoint(ccp(0,0.5))
    -- taskRewardLb:setPosition(ccp(10,rewardBgSp:getContentSize().height-20))
    -- taskRewardLb:setColor(G_ColorYellowPro)
    -- rewardBgSp:addChild(taskRewardLb,1)

    local rewardBgSp=G_addScale9Sp(dialogBg, ccp(10, 110), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(size.width-20, 210), {anchorCcp=ccp(0,0), childNum=0} )
    local sp2=G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)*0.5,G_getH(rewardBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), taskRewardStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- 显示奖励
    local rewardTb = nil
    -- 显示类型：额外奖励或者被掠夺
    local showType = nil
    -- 奖励倍率：200或-50
    local showNum = nil
    if tradeState==0 then
        local boxReward = FormatItem(alienWeaponTradingCfg.boxReward[tradeInfo.color])
        local maybeReward
        if SizeOfTable(tradeInfo.reward)>0 then
            maybeReward = FormatItem(tradeInfo.reward)
        else
            maybeReward = FormatItem(alienWeaponTradingCfg.maybeReward[tradeInfo.color])
        end
        rewardTb = {}
        for k,v in pairs(boxReward) do
            v.isBox = true
            table.insert(rewardTb,v)
        end
        if maybeReward then
            for k,v in pairs(maybeReward) do
                table.insert(rewardTb,v)
            end
        end
        -- 额外奖励开始时间戳
        local addRwardSt = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.doubleTime[1]
        -- 额外奖励结束时间戳
        local addRwardEt = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.doubleTime[2]
        -- 在额外奖励时间之内
        if base.serverTime>=addRwardSt and base.serverTime<=addRwardEt then
            showType = 1
            showNum = (2*100).."%"
            for k,v in pairs(maybeReward) do
                v.num = v.num*2
            end
        end
    elseif tradeInfo.reward and SizeOfTable(tradeInfo.reward)>0 then
        -- 被掠夺了
        if tradeInfo.isRobbed and tonumber(tradeInfo.isRobbed)>0 then
            showType = 2
            showNum = (-50).."%"
        else
            -- 双倍奖励
            if tradeInfo.rewardRate and tonumber(tradeInfo.rewardRate)>1 then
                showType = 1
                showNum = (tradeInfo.rewardRate*100).."%"
            end
        end
        rewardTb = {}
        -- 先显示宝箱奖励
        local boxReward = FormatItem(alienWeaponTradingCfg.boxReward[tradeInfo.color])
        if showType==2 then -- 舰队已经被掠夺，宝箱需要分开显示
            for k,v in pairs(boxReward) do
                for num=1,v.num do
                    local newReward = G_clone(v)
                    newReward.num = 1
                    -- 最后一个宝箱显示被掠夺
                    if num==v.num then
                        newReward.showFlag = true
                    else
                        newReward.showFlag = false
                    end
                    newReward.isBox = true
                    table.insert(rewardTb,newReward)
                end
            end
        else
            for k,v in pairs(boxReward) do
                v.showFlag = false
                v.isBox = true
                table.insert(rewardTb,v)
            end
        end
        -- 显示随机奖励
        if SizeOfTable(tradeInfo.reward)>0 then
            local maybeReward = FormatItem(tradeInfo.reward)
            for k,v in pairs(maybeReward) do
                table.insert(rewardTb,v)
            end
        else
            local maybeReward = FormatItem(alienWeaponTradingCfg.maybeReward[tradeInfo.color])
            for k,v in pairs(maybeReward) do
                table.insert(rewardTb,v)
            end
        end
    end

    -- 被掠夺显示标记
    local function showRobbedBox(parent,pos)
        
        local fontSize = 22
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 20
            if G_isIOS()==false then
                fontSize = fontSize - 2
            end
        end
        local maskLb = GetTTFLabelWrap(getlocal("alienWeapon_reward_is_rob"),fontSize,CCSizeMake(95,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        maskLb:setAnchorPoint(ccp(0.5,0.5))
        maskLb:setPosition(pos)
        parent:addChild(maskLb,3)

        local maskBg = CCSprite:createWithSpriteFrameName("reward_isRobbed_bg.png")
        maskBg:setAnchorPoint(ccp(0.5,0.5))
        maskBg:setPosition(pos)
        local scaleY = maskLb:getContentSize().height/maskBg:getContentSize().height
        scaleY = scaleY<1 and 1 or scaleY
        maskBg:setScaleY(scaleY)
        parent:addChild(maskBg,2)
    end

    if rewardTb then
        -- 奖励数量
        local rewardNum = SizeOfTable(rewardTb)
        if rewardNum<5 then
            -- 显示奖励
            for k,v in pairs(rewardTb) do
                local iconSp = G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
                iconSp:setTouchPriority(-(layerNum-1)*20-2)
                rewardBgSp:addChild(iconSp,1)
                if v.showFlag==true then
                    showRobbedBox(rewardBgSp,ccp(iconSp:getPositionX()+50,iconSp:getPositionY()))
                else
                    if v.showFlag==nil and v.isBox==nil then
                        alienWeaponTradeVoApi:showLeftTopFlag(iconSp,showType,showNum)
                    end
                end
            end
        else
            local cellWidth = 120
            local cellHeight = 100
            local tv
            local function tvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return rewardNum
                elseif fn=="tableCellSizeForIndex" then
                    local tmpSize=CCSizeMake(cellWidth,cellHeight)
                    return  tmpSize
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local award = rewardTb[idx+1]
                    local function checkIsScrolled()
                        if tv and tv:getIsScrolled()==true then
                            return false
                        end
                    end
                    local iconSp = G_getItemIcon(award,cellHeight,true,layerNum,checkIsScrolled,nil,nil,nil,nil,true)
                    iconSp:setAnchorPoint(ccp(0.5,0))
                    iconSp:setPosition(ccp(cellWidth/2,0))
                    iconSp:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(iconSp,1)
                    if award.showFlag==true then
                        showRobbedBox(rewardBgSp,ccp(iconSp:getPositionX(),iconSp:getPositionY()+50))
                    else
                        if award.showFlag==nil and award.isBox==nil then
                            alienWeaponTradeVoApi:showLeftTopFlag(iconSp,showType,showNum)
                        end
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
            local hd=LuaEventHandler:createHandler(tvCallBack)
            tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(rewardBgSp:getContentSize().width-10,cellHeight),nil)
            tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
            tv:setPosition(ccp(5,(rewardBgSp:getContentSize().height-141)/2))
            tv:setMaxDisToBottomOrTop(120)
            rewardBgSp:addChild(tv,1)
        end
    end

    -- 等待领取任务
    if tradeState==0 then
        -- 开始护航,去设置部队
        local function sureHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienWeaponTradeVoApi:checkOldTradeStatus(0) ~= 0 then
                do return end
            end
            -- 判断今天完成的护航任务数量是否达到上限
            if alienWeaponTradeVoApi:getCompleteTaskNum()<alienWeaponTradingCfg.taskNum then
                alienWeaponTradeVoApi:showSetTroopDialog(tradeInfo.id,layerNum)
                self:close()
            else
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_crash_prompt"),nil,layerNum+1)
            end
        end
        local sbBtnStr=getlocal("goStr2")..getlocal("alienWeapon_trade")
        if G_isLongLanguage() then
            sbBtnStr=getlocal("alienWeapon_trade")
        end
        local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,1,sbBtnStr,22)
        local sureMenu=CCMenu:createWithItem(sureItem)
        sureMenu:setPosition(ccp(self.bgSize.width/2,70))
        sureMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(sureMenu)
    elseif tradeState==1 then
        -- 部队信息
        local function troopInfoHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            alienWeaponTradeVoApi:showSetTroopDialog(tradeInfo.id,layerNum,true)
        end
        local troopInfoItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",troopInfoHandler,1,getlocal("forceInformation"),22)
        local troopInfoMenu=CCMenu:createWithItem(troopInfoItem)
        troopInfoMenu:setPosition(ccp(self.bgSize.width/2-115,70))
        troopInfoMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(troopInfoMenu)

        -- 放弃任务
        local function giveUpHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function confirmHandler()
                local function giveUpCallBack()
                    eventDispatcher:dispatchEvent("alienWeapon.trade.refresh",{id=tradeInfo.id})
                    self:close()
                end
                alienWeaponTradeVoApi:giveUpTask(giveUpCallBack,tradeInfo.id)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("alienWeapon_trade_task_give_up"),nil,layerNum+1)
        end
        local sbBtnStr=getlocal("dailyTaskCancel")..getlocal("task")
        if G_isLongLanguage() then
            sbBtnStr=getlocal("dailyTaskCancel")
        end
        local giveUpItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",giveUpHandler,1,sbBtnStr,22)
        local giveUpMenu=CCMenu:createWithItem(giveUpItem)
        giveUpMenu:setPosition(ccp(self.bgSize.width/2+115,70))
        giveUpMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(giveUpMenu)
    end

    self:show()

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    return self.dialogLayer
end

-- 异星武器 护航结束 领取奖励界面
function smallDialog:showAlienWeaponTradeRewardDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
    local sd=smallDialog:new()
    sd:initAlienWeaponTradeRewardDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
end

function smallDialog:initAlienWeaponTradeRewardDialog(bgSrc,size,inRect,isuseami,layerNum,title,tradeInfo)
    self.isTouch=nil
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 600)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    -- self:addCommonBlueBg(dialogBg,self.bgSize)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if title then
        local titleLb=GetTTFLabel(title,22)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(size.width*0.5,self.bgSize.height-titleLb:getContentSize().height/2-10))
        dialogBg:addChild(titleLb)
    end

    -- local startPosY = size.height - 115
    
    -- -- 任务奖励的背景
    -- local rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
    -- rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,210))
    -- rewardBgSp:setAnchorPoint(ccp(0,1))
    -- rewardBgSp:setPosition(ccp(20,startPosY))
    -- dialogBg:addChild(rewardBgSp,1)

    -- local taskRewardLb = GetTTFLabel(getlocal("heroTrial_reward"),25)
    -- taskRewardLb:setAnchorPoint(ccp(0,0.5))
    -- taskRewardLb:setPosition(ccp(15,rewardBgSp:getContentSize().height-22))
    -- taskRewardLb:setColor(G_ColorYellowPro)
    -- rewardBgSp:addChild(taskRewardLb,1)

    local rewardBgSp=G_addScale9Sp(dialogBg, ccp(10, size.height - 60), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(size.width-20, 210), {anchorCcp=ccp(0,1), childNum=0} )
    local sp2=G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)*0.5,G_getH(rewardBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("heroTrial_reward"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local showType = nil
    local showNum = nil
    if tradeInfo.isRobbed and tonumber(tradeInfo.isRobbed)>0 then
        showType = 2
        showNum = (-50).."%"
    else
        if tradeInfo.rewardRate and tonumber(tradeInfo.rewardRate)>1 then
            showType = 1
            showNum = (tradeInfo.rewardRate*100).."%"
        end
    end
    -- 遍历任务奖励
    if tradeInfo.reward and SizeOfTable(tradeInfo.reward)>0 then
        -- 奖励格式化
        local rewardTb = FormatItem(tradeInfo.reward)
        -- 奖励数量
        local rewardNum = SizeOfTable(rewardTb)
        if rewardNum<5 then
            -- 显示奖励
            for k,v in pairs(rewardTb) do
                local iconSp = G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
                iconSp:setTouchPriority(-(layerNum-1)*20-2)
                rewardBgSp:addChild(iconSp,1)

                alienWeaponTradeVoApi:showLeftTopFlag(iconSp,showType,showNum)
            end
        else
            local cellWidth = 120
            local cellHeight = 100
            local tv
            local function tvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return rewardNum
                elseif fn=="tableCellSizeForIndex" then
                    local tmpSize=CCSizeMake(cellWidth,cellHeight)
                    return  tmpSize
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local award = rewardTb[idx+1]
                    local function checkIsScrolled()
                        if tv and tv:getIsScrolled()==true then
                            return false
                        end
                    end
                    local iconSp = G_getItemIcon(award,cellHeight,true,layerNum,checkIsScrolled,nil,nil,nil,nil,true)
                    iconSp:setAnchorPoint(ccp(0.5,0))
                    iconSp:setPosition(ccp(cellWidth/2,0))
                    iconSp:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(iconSp,1)
                    
                    alienWeaponTradeVoApi:showLeftTopFlag(iconSp,showType,showNum)
                    return cell
                elseif fn=="ccTouchBegan" then
                    isMoved=false
                    return true
                elseif fn=="ccTouchMoved" then
                    isMoved=true
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd=LuaEventHandler:createHandler(tvCallBack)
            tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(rewardBgSp:getContentSize().width-10,cellHeight),nil)
            tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
            tv:setPosition(ccp(5,(rewardBgSp:getContentSize().height-141)/2))
            tv:setMaxDisToBottomOrTop(120)
            rewardBgSp:addChild(tv,1)
        end
    end

    -- 宝箱的背景
    -- local rewardBoxBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
    -- rewardBoxBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,210))
    -- rewardBoxBgSp:setAnchorPoint(ccp(0,1))
    -- rewardBoxBgSp:setPosition(ccp(20,rewardBgSp:getPositionY()-rewardBgSp:getContentSize().height-30))
    -- dialogBg:addChild(rewardBoxBgSp,1)

    -- local taskRewardLb = GetTTFLabel(getlocal("chestText")..getlocal("award"),25)
    -- taskRewardLb:setAnchorPoint(ccp(0,0.5))
    -- taskRewardLb:setPosition(ccp(15,rewardBoxBgSp:getContentSize().height-22))
    -- taskRewardLb:setColor(G_ColorYellowPro)
    -- rewardBoxBgSp:addChild(taskRewardLb,1)


    local rewardBoxBgSp=G_addScale9Sp(dialogBg, ccp(10, rewardBgSp:getPositionY()-rewardBgSp:getContentSize().height-10), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(size.width-20, 180), {anchorCcp=ccp(0,1), childNum=0} )
    local sp2=G_addSp(rewardBoxBgSp, ccp(G_getW(rewardBoxBgSp)*0.5,G_getH(rewardBoxBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(sp2, G_getC(sp2), getlocal("chestText")..getlocal("award"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- 遍历宝箱奖励
    if alienWeaponTradingCfg.boxReward and alienWeaponTradingCfg.boxReward[tradeInfo.color] then
        -- 奖励格式化
        local boxReward = FormatItem(alienWeaponTradingCfg.boxReward[tradeInfo.color])
        local rewardTb = {}
        if showType==2 then -- 舰队已经被掠夺，宝箱需要分开显示
            for k,v in pairs(boxReward) do
                for num=1,v.num do
                    local newReward = G_clone(v)
                    newReward.num = 1
                    -- 最后一个宝箱显示被掠夺
                    if num==v.num then
                        newReward.showFlag = true
                    end
                    table.insert(rewardTb,newReward)
                end
            end
        else
            rewardTb = boxReward
        end
        -- 显示奖励
        for k,v in pairs(rewardTb) do
            local iconSp = G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
            iconSp:setTouchPriority(-(layerNum-1)*20-2)
            rewardBoxBgSp:addChild(iconSp,1)
            -- 被掠夺
            if v.showFlag==true then

                local fontSize = 22
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    fontSize = 20
                    if G_isIOS()==false then
                        fontSize = fontSize - 2
                    end
                end
                local maskLb = GetTTFLabelWrap(getlocal("alienWeapon_reward_is_rob"),fontSize,CCSizeMake(95,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                maskLb:setAnchorPoint(ccp(0.5,0.5))
                maskLb:setPosition(ccp(iconSp:getPositionX()+50,iconSp:getPositionY()))
                rewardBoxBgSp:addChild(maskLb,3)

                local maskBg = CCSprite:createWithSpriteFrameName("reward_isRobbed_bg.png")
                maskBg:setAnchorPoint(ccp(0.5,0.5))
                maskBg:setPosition(maskLb:getPosition())
                local scaleY = (maskLb:getContentSize().height+30)/maskBg:getContentSize().height
                scaleY = scaleY<1 and 1 or scaleY
                maskBg:setScaleY(scaleY)
                rewardBoxBgSp:addChild(maskBg,2)
            end
        end
    end

    -- 任务状态
    if tradeInfo.isRobbed>0 or true then
        local robbedDesc = GetTTFLabel(getlocal("alienWeapon_trade_reward_isRobbed",{tradeInfo.robber}),23)
        robbedDesc:setAnchorPoint(ccp(0.5,1))
        robbedDesc:setPosition(ccp(size.width/2,rewardBoxBgSp:getPositionY()-rewardBoxBgSp:getContentSize().height-15))
        robbedDesc:setColor(G_ColorRed)
        dialogBg:addChild(robbedDesc,1)
    end

    -- 领取奖励
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 领取奖励回调
        local function getRewardCallBack()
            eventDispatcher:dispatchEvent("alienWeapon.trade.refresh",{id=tradeInfo.id})
            self:close()
        end
        alienWeaponTradeVoApi:receiveReward(getRewardCallBack,tradeInfo.id)
    end
    local sureItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",sureHandler,1,getlocal("newGiftsReward"),22)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(sureMenu)

    self:show()

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

-- 异星武器可掠夺舰队的信息界面
function smallDialog:showAlienWeaponRobInfoDialog(bgSrc,size,inRect,isuseami,layerNum,title,robInfo)
      local sd=smallDialog:new()
      sd:initAlienWeaponRobInfoDialog(bgSrc,size,inRect,isuseami,layerNum,title,robInfo)
end

function smallDialog:initAlienWeaponRobInfoDialog(bgSrc,size,inRect,isuseami,layerNum,title,robInfo)
    self.isTouch=nil
    self.isUseAmi=isuseami
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 630)
    inRect = CCRect(266, 60, 1, 1)
    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    -- self:addCommonBlueBg(dialogBg,self.bgSize)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-12))
    self.bgLayer:addChild(self.closeBtn,2)

    if title then
        local titleLb=GetTTFLabel(title,22)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(size.width*0.5,self.bgSize.height-titleLb:getContentSize().height/2-10))
        dialogBg:addChild(titleLb)
    end

    G_addSp(dialogBg, ccp(size.width*0.5, size.height-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local function getCellHeight()
        -- 玩家基础信息
        local sizeHeight = 120 
        -- 奖励上下空余
        sizeHeight = sizeHeight + 35 
        -- 奖励数量
        if robInfo.reward then
            local rewarTb = FormatItem(robInfo.reward)
            
            local rewardNum = SizeOfTable(rewarTb)
            rewardNum = math.ceil(rewardNum/2)
            sizeHeight = sizeHeight + rewardNum*105 + 50 -- 一共几行奖励
        end
        -- 部队详情
        sizeHeight = sizeHeight + 3*145 + 80 + 20 -- 一共3行部队
        return sizeHeight
    end

    -- cell宽度
    local cellWidth = self.bgSize.width
    -- cell高度
    local cellHeight = getCellHeight()
    -- 不能小于tv的高度
    cellHeight = cellHeight>(self.bgSize.height-130) and cellHeight or (self.bgSize.height-130)
    -- 颜色
    local colorTb = {G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple}
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellPosX = 10
            local cellPosY = cellHeight
            -- 玩家基础信息
            local userInfo = robInfo.userInfo
            if userInfo then

                local headPicName = userInfo.pic
                local photoSp=playerVoApi:getPlayerPhotoSpById(alienWeaponTradeVoApi:getRobHeadPic(headPicName))--新版人物头像
                -- local iconSp = GetBgIcon(personPhotoName,nil,nil,65,100)
                local iconSp = CCSprite:createWithSpriteFrameName("Icon_BG.png")
                iconSp:setScale(100/iconSp:getContentSize().width)
                iconSp:setAnchorPoint(ccp(0,1))
                iconSp:setPosition(ccp(cellPosX+10,cellPosY))
                cell:addChild(iconSp,1)

                photoSp:setScale(65/photoSp:getContentSize().width)
                photoSp:setPosition(getCenterPoint(iconSp))
                iconSp:addChild(photoSp)

                local fontSize = 23
                if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                    fontSize = 19
                end

                local nameLb = GetTTFLabel(alienWeaponTradeVoApi:getRobotNameStr(userInfo.name),fontSize)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setColor(colorTb[robInfo.color])
                nameLb:setPosition(ccp(iconSp:getPositionX()+120+5,iconSp:getPositionY()))
                cell:addChild(nameLb,1)

                local levelLb = GetTTFLabel(getlocal("world_war_level",{userInfo.level}),fontSize,CCSizeMake(self.bgSize.width-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                levelLb:setAnchorPoint(ccp(0,0.5))
                levelLb:setPosition(ccp(iconSp:getPositionX()+120+5,iconSp:getPositionY()-50))
                cell:addChild(levelLb,1)

                local powerLb = GetTTFLabel(getlocal("world_war_power",{FormatNumber(userInfo.power)}),fontSize,CCSizeMake(self.bgSize.width-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                powerLb:setAnchorPoint(ccp(0,0))
                powerLb:setPosition(ccp(iconSp:getPositionX()+120+5,iconSp:getPositionY()-100))
                cell:addChild(powerLb,1)

                cellPosY = cellPosY - 100
            end

            cellPosY = cellPosY - 15
            -- 遍历收益
            if robInfo.reward then
                -- 格式化奖励
                local rewarTb = FormatItem(robInfo.reward)
                local robRewardNum = SizeOfTable(rewarTb) 
                -- tv的背景
                -- local rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
                -- rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-30,105*math.ceil(robRewardNum/2)+50))
                -- rewardBgSp:setAnchorPoint(ccp(0,1))
                -- rewardBgSp:setPosition(ccp(cellPosX,cellPosY))
                -- cell:addChild(rewardBgSp,1)

                -- -- 掠夺收益
                -- local robRewardLb = GetTTFLabel(getlocal("alienWeapon_rob_reward"),23)
                -- robRewardLb:setAnchorPoint(ccp(0.5,1))
                -- robRewardLb:setPosition(ccp(rewardBgSp:getContentSize().width/2,rewardBgSp:getContentSize().height-7))
                -- robRewardLb:setColor(G_ColorYellowPro)
                -- rewardBgSp:addChild(robRewardLb,1)

                local rewardBgSp=G_addScale9Sp(cell, ccp(cellPosX,cellPosY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-20,105*math.ceil(robRewardNum/2)+50), {anchorCcp=ccp(0,1), childNum=0} )
                local sp2=G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)*0.5,G_getH(rewardBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
                G_addLb(sp2, G_getC(sp2), getlocal("alienWeapon_rob_reward"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

                local sbSize=22
                if G_isLongLanguage()==true then
                    sbSize=18
                end
                -- 显示所有道具
                for k,v in pairs(rewarTb) do
                    local iconSp = G_getItemIcon(v,100)
                    local iconScale = 0.8
                    iconSp:setScale(iconScale)
                    iconSp:setAnchorPoint(ccp(0,1))
                    local posX = cellPosX
                    if k%2==0 then
                        posX = self.bgSize.width/2 - 5
                    end
                    iconSp:setPosition(ccp(posX,rewardBgSp:getContentSize().height - 55 - math.floor((k-1)/2)*(105)))
                    rewardBgSp:addChild(iconSp,1)

                    local nameLb = GetTTFLabelWrap(v.name,sbSize,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0,1))
                    nameLb:setPosition(ccp(posX+iconSp:getContentSize().width*iconScale+5,iconSp:getPositionY()))
                    rewardBgSp:addChild(nameLb,1)
                    
                    local numLb = GetTTFLabel(v.num,sbSize)
                    numLb:setAnchorPoint(ccp(0,0))
                    numLb:setPosition(ccp(posX+iconSp:getContentSize().width*iconScale+10,iconSp:getPositionY()-iconSp:getContentSize().height*iconScale))
                    rewardBgSp:addChild(numLb,1)
                end
                cellPosY = cellPosY - rewardBgSp:getContentSize().height - 20
            end

            if robInfo.troop then

                -- -- 部队的背景
                -- local rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
                -- rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-30,140*3+80))
                -- rewardBgSp:setAnchorPoint(ccp(0,1))
                -- rewardBgSp:setPosition(ccp(cellPosX,cellPosY))
                -- cell:addChild(rewardBgSp,1)

                -- -- 部队详情
                -- local troopInfoLb = GetTTFLabel(getlocal("fleet_slot_title"),23)
                -- troopInfoLb:setAnchorPoint(ccp(0.5,1))
                -- troopInfoLb:setPosition(ccp(rewardBgSp:getContentSize().width/2,rewardBgSp:getContentSize().height-7))
                -- troopInfoLb:setColor(G_ColorYellowPro)
                -- rewardBgSp:addChild(troopInfoLb,1)

                local rewardBgSp=G_addScale9Sp(cell, ccp(cellPosX,cellPosY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.bgSize.width-30,140*3+80), {anchorCcp=ccp(0,1), childNum=0} )
                local sp2=G_addSp(rewardBgSp, ccp(G_getW(rewardBgSp)*0.5,G_getH(rewardBgSp)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
                G_addLb(sp2, G_getC(sp2), getlocal("fleet_slot_title"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

                local troopInfo
                -- 排列舰队
                for i=0,1,1 do
                    for j=0,2,1 do
                        local index=((j+1)+(i*3))
                        local shipPosX = rewardBgSp:getContentSize().width/2+2
                        local shipPosY = rewardBgSp:getContentSize().height - 51
                        -- 舰队背景
                        local tankBgSp=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg.png")
                        tankBgSp:setAnchorPoint(ccp(0,1))
                        local tankScale = 0.9
                        tankBgSp:setScale(tankScale)
                        tankBgSp:setPosition(ccp(shipPosX-(tankBgSp:getContentSize().width*tankScale+4)*i,shipPosY-tankBgSp:getContentSize().height*tankScale*j-5*j))
                        rewardBgSp:addChild(tankBgSp,1)
                        -- local tankBgSp=G_addScale9Sp(rewardBgSp, ccp(shipPosX-(280*tankScale+4)*i,shipPosY-157*tankScale*j-5*j), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(280,157), {anchorCcp=ccp(0,1), childNum=0, scale=0.9} )
                        -- 数字标记
                        local numberSp = CCSprite:createWithSpriteFrameName("troops_pos_"..index..".png")
                        numberSp:setAnchorPoint(ccp(1,0))
                        numberSp:setPosition(ccp(tankBgSp:getContentSize().width-8,8))
                        tankBgSp:addChild(numberSp,1)
                        -- 该玩家护航舰队数据
                        troopInfo = robInfo.troop[index]
                        if troopInfo==nil or SizeOfTable(troopInfo)<=0 then
                            -- 没有tank的时候显示标记
                            local signSp=CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                            signSp:setAnchorPoint(ccp(0.5,0.5))
                            signSp:setPosition(ccp(tankBgSp:getContentSize().width/2,tankBgSp:getContentSize().height/2-15))
                            tankBgSp:addChild(signSp,1)
                        else

                            local shipId = RemoveFirstChar(troopInfo[1]) 
                            shipId = tonumber(shipId)

                            local shipIconSp=CCSprite:createWithSpriteFrameName(tankCfg[shipId].icon)
                            local shipIconScale = 0.6
                            shipIconSp:setScale(shipIconScale)
                            shipIconSp:setAnchorPoint(ccp(0,0.5))
                            shipIconSp:setPosition(ccp(tankBgSp:getPositionX()+10,tankBgSp:getPositionY()-tankBgSp:getContentSize().height*tankScale/2-15))
                            rewardBgSp:addChild(shipIconSp,1)
                            
                            local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[shipId].name),22,CCSizeMake(tankBgSp:getContentSize().width*tankScale-shipIconSp:getContentSize().width*shipIconScale-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            soldiersLbName:setAnchorPoint(ccp(0,1))
                            soldiersLbName:setPosition(ccp(shipIconSp:getPositionX()+shipIconSp:getContentSize().width*shipIconScale+5,shipIconSp:getPositionY()+shipIconSp:getContentSize().width*shipIconScale/2))
                            rewardBgSp:addChild(soldiersLbName,1)
                            
                            local tankNum = troopInfo[2]
                            local soldiersLbNum = GetTTFLabel(tankNum,22)
                            soldiersLbNum:setAnchorPoint(ccp(0,0))
                            soldiersLbNum:setPosition(ccp(soldiersLbName:getPositionX(),shipIconSp:getPositionY()-shipIconSp:getContentSize().width*shipIconScale/2+5))
                            rewardBgSp:addChild(soldiersLbNum,1)
                        end
                    end
                end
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
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(size.width-10,size.height-170),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    tv:setPosition(ccp(5,100))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv,2)

    -- 掠夺舰队,去设置部队
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function gotoRob()
            -- 掠夺次数没了，需要消费钻石
            local gemsCost = alienWeaponTradeVoApi:getRobCostGems()
            if gemsCost==-1 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_no_buy_num"),nil,layerNum+1)
                do return end
            end
            local function showSetTroopDialogFunc()
                alienWeaponTradeVoApi:showSetTroopDialog(robInfo.id,layerNum,nil,gemsCost)
                self:close()
            end
            -- 需要花费钻石
            if gemsCost>0 then
                local function onConfirm()
                    -- 判断钻石是否足够
                    local needGem = gemsCost - playerVoApi:getGems()
                    if needGem>0 then
                        GemsNotEnoughDialog(nil,nil,needGem,layerNum+1,gemsCost)
                    else
                        showSetTroopDialogFunc()
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_not_free",{gemsCost,alienWeaponTradingCfg.addAttackNum}),nil,layerNum+1)
            else
                showSetTroopDialogFunc()
            end
        end
        if robInfo.userInfo and robInfo.userInfo.aName~="" and allianceVoApi:isSameAlliance(robInfo.userInfo.aName)==true then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoRob,getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_same_alliance"),nil,layerNum+1)
        else
            gotoRob()
        end
    end
    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,1,getlocal("help4_t3_t3"),22)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,55))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu) 

    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

-- 异星武器 神秘探索选择难度
function smallDialog:showAlienWeaponExploreSelectDiffDialog(bgSrc,size,inRect,isuseami,layerNum,title,seaId,parent)
    local sd=smallDialog:new()
    sd:initAlienWeaponExploreSelectDiffDialog(bgSrc,size,inRect,isuseami,layerNum,title,seaId,parent)
end

function smallDialog:initAlienWeaponExploreSelectDiffDialog(bgSrc,size,inRect,isuseami,layerNum,title,seaId,parent)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    self:addCommonBlueBg(dialogBg,self.bgSize)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn,2)

    if title then
        local titleSize=40
        local posX=self.bgSize.width/2
        if G_getCurChoseLanguage()=="ru" then
            titleSize=28
            posX=posX-30
        end
        local titleLb=GetTTFLabel(title,G_t9)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb,2)
    end

    -- 选择的难度等级 默认是1
    local selectDiffLevel = 1 
    -- 奖励背景(容器)
    local rewardBgSp = nil
    -- 显示奖励  更换难度  奖励重新刷新
    local function showRewardTv()
        -- 移除已经有的
        if rewardBgSp~=nil then
            rewardBgSp:removeFromParentAndCleanup(true)
            rewardBgSp = nil
        end

        -- tv的背景
        rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
        rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,210))
        rewardBgSp:setAnchorPoint(ccp(0,0))
        rewardBgSp:setPosition(ccp(20,135))
        dialogBg:addChild(rewardBgSp,2)

        -- 可能获得：
        local rewardLb = GetTTFLabel(getlocal("alienWeapon_explore_reward"),G_t4)
        rewardLb:setAnchorPoint(ccp(0,0.5))
        rewardLb:setPosition(ccp(10,rewardBgSp:getContentSize().height-20))
        -- rewardLb:setColor(G_ColorYellowPro)
        rewardBgSp:addChild(rewardLb,1)

        local rewardCfg = alienWeaponSecretSeaCfg.doneClientReward[seaId]
        if alienWeaponStoneVoApi:checkFuncOpen()==true then
            rewardCfg = alienWeaponSecretSeaCfg.doneClientReward2[seaId]
        end
        local rewardData = rewardCfg[selectDiffLevel]
        -- 遍历任务奖励
        if rewardData and SizeOfTable(rewardData)>0 then
            -- 奖励格式化
            local rewardTb = FormatItem(rewardData,nil,true)
            -- 奖励数量
            local rewardNum = SizeOfTable(rewardTb)
            if rewardNum<5 then
                -- 显示奖励
                for k,v in pairs(rewardTb) do
                    local iconSp = G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
                    iconSp:setAnchorPoint(ccp(0,0.5))
                    iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
                    iconSp:setTouchPriority(-(layerNum-1)*20-2)
                    rewardBgSp:addChild(iconSp,1)
                end
            else
                local cellWidth = 120
                local cellHeight = 100
                local tv
                local function tvCallBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return rewardNum
                    elseif fn=="tableCellSizeForIndex" then
                        local tmpSize=CCSizeMake(cellWidth,cellHeight)
                        return  tmpSize
                    elseif fn=="tableCellAtIndex" then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()

                        local award = rewardTb[idx+1]
                        local function checkIsScrolled()
                            if tv and tv:getIsScrolled()==true then
                                return false
                            end
                        end
                        local iconSp = G_getItemIcon(award,cellHeight,true,layerNum,checkIsScrolled,nil,nil,nil,nil,true)
                        iconSp:setAnchorPoint(ccp(0.5,0))
                        iconSp:setPosition(ccp(cellWidth/2,0))
                        iconSp:setTouchPriority(-(layerNum-1)*20-2)
                        cell:addChild(iconSp,1)
                        
                        return cell
                    elseif fn=="ccTouchBegan" then
                        isMoved=false
                        return true
                    elseif fn=="ccTouchMoved" then
                        isMoved=true
                    elseif fn=="ccTouchEnded"  then
                    end
                end
                local hd=LuaEventHandler:createHandler(tvCallBack)
                tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(rewardBgSp:getContentSize().width-10,cellHeight),nil)
                tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
                tv:setPosition(ccp(5,(rewardBgSp:getContentSize().height-141)/2))
                tv:setMaxDisToBottomOrTop(120)
                rewardBgSp:addChild(tv,1)
            end
        end
    end

    -- 初始化奖励
    showRewardTv()

    local startPosY = self.bgSize.height - 120

    local addStr=""
    if G_isLongLanguage() then
      addStr=" "
    end
    -- 选择难度
    local selectDiffLb = GetTTFLabel(getlocal("dailyAnswer_tab1_btn")..addStr..getlocal("alienWeapon_explore_diff"),G_t4)
    selectDiffLb:setAnchorPoint(ccp(0,0.5))
    selectDiffLb:setPosition(ccp(30,startPosY))
    selectDiffLb:setColor(G_ColorYellowPro)
    dialogBg:addChild(selectDiffLb,2)

    -- 当前解锁的最大难度等级
    local unlockDiffLevel = alienWeaponExploreVoApi:getSeaUnlockDiff(seaId)
    -- 按钮item数组
    local menuArray = CCArray:create()
    -- 存储按下状态的精灵
    local checkBoxTb = {}
    for k=1,alienWeaponSecretSeaCfg.difficult do

        local function selectDifficultyHandler(tag)
            PlayEffect(audioCfg.mouseClick)
            local diffLevel = tag%100
            if diffLevel>unlockDiffLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_explore_diff_lock",{getlocal("heroTrial_difficulty2_"..(diffLevel-1)),alienWeaponExploreVoApi:getNeedExploreNum(seaId,diffLevel)}),30)
                do return end
            end
            -- 选择有变化
            if diffLevel~=selectDiffLevel then
                -- 更新选择难度等级
                selectDiffLevel = diffLevel
                -- 显示选中状态
                for m,n in pairs(checkBoxTb) do
                    if n.setVisible then
                        if m==selectDiffLevel then
                            n:setVisible(true)
                        else
                            n:setVisible(false)
                        end
                    end
                end
                -- 刷新奖励
                showRewardTv()
            end
            -- 引导下一步
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==20)then
                otherGuideMgr:toNextStep(21)
            end
        end
        local btnPicName = "explore_diff_btn_"..k..".png"
        local btnPicNameDown = "explore_diff_btn_"..k.."_down.png"
        -- 未解锁更换图片
        if k>unlockDiffLevel then
            btnPicName = "explore_diff_btn_lock.png"
            btnPicNameDown = btnPicName
        end
        local diffItem = GetButtonItem(btnPicName,btnPicNameDown,btnPicNameDown,selectDifficultyHandler)
        diffItem:setAnchorPoint(ccp(0.5,0.5))
        diffItem:setPosition(ccp(100+190*(k-1),selectDiffLb:getPositionY()-115))
        diffItem:setTag(100+k) -- 防坑，有些子精灵tag123被占
        menuArray:addObject(diffItem)

        -- 选中状态
        local checkBoxSp = CCSprite:createWithSpriteFrameName("explore_diff_btn_"..k.."_down.png")
        checkBoxSp:setAnchorPoint(ccp(0.5,0.5))
        checkBoxSp:setPosition(getCenterPoint(diffItem))
        if k==unlockDiffLevel then
            checkBoxSp:setVisible(true)
            selectDiffLevel = unlockDiffLevel
        else
            checkBoxSp:setVisible(false)
        end
        diffItem:addChild(checkBoxSp,1)
        -- 存储 用于更新状态
        checkBoxTb[k] = checkBoxSp

        -- 难度
        local diffLb = GetTTFLabel(getlocal("heroTrial_difficulty2_"..k),G_t11)
        diffLb:setAnchorPoint(ccp(0.5,0.5))

        local diffSp = LuaCCScale9Sprite:createWithSpriteFrameName("explore_word_bg.png",CCRect(64,14,2,2),function()end)
        local bgSize = CCSizeMake(128,30)
        if bgSize.width<diffLb:getContentSize().width then
            bgSize.width = diffLb:getContentSize().width
        end
        if bgSize.height<diffLb:getContentSize().height then
            bgSize.height = diffLb:getContentSize().height
        end
        diffSp:setContentSize(bgSize)
        diffSp:setAnchorPoint(ccp(0.5,0.5))
        diffSp:setPosition(ccp(diffItem:getPositionX(),diffItem:getPositionY()-95))
        dialogBg:addChild(diffSp,2)

        diffLb:setPosition(getCenterPoint(diffSp))
        diffSp:addChild(diffLb,1)
    end
    local diffMenu = CCMenu:createWithArray(menuArray)
    diffMenu:setPosition(ccp(0,0))
    diffMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(diffMenu,2)

    -- 进入海域，准备选择海岛探索
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function selectCallBack()
            -- 显示选择海域的海岛
            alienWeaponExploreVoApi:showAlienWeaponExploreDialog()
            -- 关闭选择海域的界面
            if parent and parent.close then
                parent:close()
            end
        end
        alienWeaponExploreVoApi:selectSeaAndDifficult(selectCallBack,seaId,selectDiffLevel)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("allianceWar_enter"),25)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,75))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu,2) 
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==19)then
        otherGuideMgr:toNextStep(20)
    end

    return self.dialogLayer
end

-- 异星武器 探索之后未发现boss显示奖励
function smallDialog:showAlienWeaponExploreAddExpDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,addExp)
    local sd=smallDialog:new()
    sd:initAlienWeaponExploreAddExpDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,addExp)
end

function smallDialog:initAlienWeaponExploreAddExpDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,addExp)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    local titleSize = 40
    local fontSize = 25
    local contentFontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="cn" then
        titleSize = 28
        fontSize = 22
        contentFontSize = 18
    end
    local posX=self.bgSize.width/2
    local titleLb=GetTTFLabel(title,titleSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb,1)

    local contentLb = GetTTFLabelWrap(content,contentFontSize,CCSizeMake(self.bgSize.width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    contentLb:setAnchorPoint(ccp(0.5,1))
    contentLb:setPosition(ccp(posX,self.bgSize.height-115))
    dialogBg:addChild(contentLb,2)

    -- 显示经验icon
    if addExp then
        -- 获取格式数据
        local name,pic,desc,iconbg = alienWeaponVoApi:getWeaponOrFragmentItem("exp")
        -- 组装
        local item = { type="aw",key="exp",id="exp",name=name,pic=pic,desc=desc,iconbg=iconbg,num=addExp }
        local expIcon = G_getItemIcon(item,100,true,layerNum,nil,nil,nil,nil,nil,true)
        expIcon:setAnchorPoint(ccp(0.5,0))
        expIcon:setPosition(ccp(posX,220))
        expIcon:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(expIcon,2)

        local exploreLb = GetTTFLabel(getlocal("alienWeapon_explore_reward1"),fontSize)
        exploreLb:setAnchorPoint(ccp(0.5,0.5))
        exploreLb:setPosition(ccp(posX,expIcon:getPositionY()+expIcon:getContentSize().height+35))
        dialogBg:addChild(exploreLb,2)

        local expBgSp = CCSprite:createWithSpriteFrameName("attribute_title.png")
        expBgSp:setAnchorPoint(ccp(0.5,0.5))
        expBgSp:setPosition(ccp(posX+15,exploreLb:getPositionY()))
        expBgSp:setScale((self.bgSize.width-30)/expBgSp:getContentSize().width)
        dialogBg:addChild(expBgSp,1)
    end

    local checkBox
    local isCheck = false
    local function selectAutoExchangeHandler()

        if checkBox then
            if isCheck==false then
                isCheck = true
            else
                isCheck = false
            end
            checkBox:setVisible(isCheck)
        end
        do return end
    end
    checkBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",selectAutoExchangeHandler)
    checkBox:setAnchorPoint(ccp(0.5,0.5))
    checkBox:setPosition(ccp(self.bgSize.width/2-90,150))
    checkBox:setTouchPriority(-(layerNum-1)*20-3)
    checkBox:setVisible(isCheck)
    dialogBg:addChild(checkBox,4)

    local uncheckBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",selectAutoExchangeHandler)
    uncheckBox:setAnchorPoint(ccp(0.5,0.5))
    uncheckBox:setPosition(ccp(self.bgSize.width/2-90,150))
    uncheckBox:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(uncheckBox,3)

    local onKeyLb = GetTTFLabelWrap(getlocal("alienWeapon_not_prompt_day"),fontSize,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    onKeyLb:setAnchorPoint(ccp(0,0.5))
    onKeyLb:setPosition(ccp(uncheckBox:getPositionX()+uncheckBox:getContentSize().width/2+10,150))
    dialogBg:addChild(onKeyLb)

    -- 确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if isCheck==true then
            alienWeaponExploreVoApi:setExploreShowExp(isCheck)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("confirm"),25)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(sureMenu,2) 
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

-- 异星武器  完全探索之前显示通关奖励(可能获得的)
function smallDialog:showAlienWeaponExploreChapterRewardDialog(bgSrc,size,inRect,isuseami,layerNum)
    local sd=smallDialog:new()
    sd:initAlienWeaponExploreChapterRewardDialog(bgSrc,size,inRect,isuseami,layerNum)
end

function smallDialog:initAlienWeaponExploreChapterRewardDialog(bgSrc,size,inRect,isuseami,layerNum)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    self:addCommonBlueBg(dialogBg,self.bgSize)

    local titleSize=40
    local posX=self.bgSize.width/2
    local titleLb=GetTTFLabel(getlocal("serverwar_reward_info"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb,1)

    -- 当前选择的海域
    local selectSea = alienWeaponExploreVoApi:getSelectSea()
    -- 当前选择的难度
    local selectDiff = alienWeaponExploreVoApi:getSelectDiff()
    -- 获取奖励配置
    local rewardCfg = alienWeaponSecretSeaCfg.doneClientReward[selectSea][selectDiff]
    if alienWeaponStoneVoApi:checkFuncOpen()==true then
        rewardCfg = alienWeaponSecretSeaCfg.doneClientReward2[selectSea][selectDiff]
    end
    if rewardCfg then
        local rewardTb = FormatItem(rewardCfg,nil,true)
        if rewardTb then

            -- tv的背景
            local rewardBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("explore_reward_bg.png",CCRect(3, 42, 1, 1),function()end)
            rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width-40,210))
            rewardBgSp:setAnchorPoint(ccp(0,0.5))
            rewardBgSp:setPosition(ccp(20,self.bgSize.height/2))
            dialogBg:addChild(rewardBgSp,2)

            -- 可能获得：
            local rewardLb = GetTTFLabel(getlocal("alienWeapon_explore_reward"),G_t4,CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rewardLb:setAnchorPoint(ccp(0,0.5))
            rewardLb:setPosition(ccp(10,rewardBgSp:getContentSize().height-20))
            -- rewardLb:setColor(G_ColorYellowPro)
            rewardBgSp:addChild(rewardLb,1)

            -- 奖励数量
            local rewardNum = SizeOfTable(rewardTb)
            if rewardNum<5 then
                -- 显示奖励
                for k,v in pairs(rewardTb) do
                    local iconSp = G_getItemIcon(v,100,true,layerNum,nil,nil,nil,nil,nil,true)
                    iconSp:setAnchorPoint(ccp(0,0.5))
                    iconSp:setPosition(ccp(20+(k-1)*120,rewardBgSp:getContentSize().height/2-20))
                    iconSp:setTouchPriority(-(layerNum-1)*20-2)
                    rewardBgSp:addChild(iconSp,1)
                end
            else
                local cellWidth = 120
                local cellHeight = 100
                local tv
                local function tvCallBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return rewardNum
                    elseif fn=="tableCellSizeForIndex" then
                        local tmpSize=CCSizeMake(cellWidth,cellHeight)
                        return  tmpSize
                    elseif fn=="tableCellAtIndex" then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()

                        local award = rewardTb[idx+1]
                        local function checkIsScrolled()
                            if tv and tv:getIsScrolled()==true then
                                return false
                            end
                        end
                        local iconSp = G_getItemIcon(award,cellHeight,true,layerNum,checkIsScrolled,nil,nil,nil,nil,true)
                        iconSp:setAnchorPoint(ccp(0.5,0))
                        iconSp:setPosition(ccp(cellWidth/2,0))
                        iconSp:setTouchPriority(-(layerNum-1)*20-2)
                        cell:addChild(iconSp,1)
                        
                        return cell
                    elseif fn=="ccTouchBegan" then
                        isMoved=false
                        return true
                    elseif fn=="ccTouchMoved" then
                        isMoved=true
                    elseif fn=="ccTouchEnded"  then
                    end
                end
                local hd=LuaEventHandler:createHandler(tvCallBack)
                tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(rewardBgSp:getContentSize().width-10,cellHeight),nil)
                tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
                tv:setPosition(ccp(5,(rewardBgSp:getContentSize().height-141)/2))
                tv:setMaxDisToBottomOrTop(120)
                rewardBgSp:addChild(tv,1)
            end
        end
    end

    -- 确定领取
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("confirm"),25)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,70))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(sureMenu,2) 
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

-- 显示神秘探索boss详情
function smallDialog:showAlienWeaponBossDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum)
      local sd=smallDialog:new()
      local dialog=sd:initAlienWeaponBossDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum)
      return sd
end
function smallDialog:initAlienWeaponBossDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleSize=40
    local posX=self.bgSize.width/2
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        titleSize=28
        posX=posX-30
    end
    local titleLb=GetTTFLabel(getlocal("alienWeapon_explore_boss_detail_title"),titleSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

    -- 选择海域
    local selectSea = alienWeaponExploreVoApi:getSelectSea()
    -- 选择难度
    local selectDiff = alienWeaponExploreVoApi:getSelectDiff()

    if selectSea>0 and selectDiff>0 then
        -- 获取经验数据格式
        local expName,expPic,expDesc,expIconbg = alienWeaponVoApi:getWeaponOrFragmentItem("exp")
        -- 基础奖励
        local reward={ { type="aw",key="exp",id="exp",name=expName,pic=expPic,desc=expDesc,iconbg=expIconbg,num=math.floor(alienWeaponSecretSeaCfg.exp.normal[selectDiff][selectSea]*alienWeaponSecretSeaCfg.exp.expBoss)} }
        local pool=alienWeaponSecretSeaCfg.bossClientReward[selectSea][selectDiff] or {}
        -- 格式化奖励池
        pool = FormatItem(pool)
        local fleetCfg=alienWeaponSecretSeaCfg.troops[selectSea][selectDiff] or {}
        fleetCfg = fleetCfg.tank
        local tank = {}
        -- 格式化tank
        if fleetCfg then
            for k,v in pairs(fleetCfg) do
                if v and SizeOfTable(v)>0 then
                    local type="o"
                    local name,pic,desc,id,noUseIdx,eType,equipId=getItem(v[1],type)
                    local num=tonumber(v[2])
                    tank[k]={name=name,num=num,pic=pic,desc=desc,id=id,type=type,key=v[1],eType=eType,equipId=equipId}
                end
            end
        end
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return 3
            elseif fn=="tableCellSizeForIndex" then
                local cellWidth=self.bgSize.width-20
                local cellHeight
                if idx==0 then
                    cellHeight=230
                elseif idx==1 then
                    if pool and SizeOfTable(pool)>0 then
                        local rowNum=math.ceil(SizeOfTable(pool)/2)
                        cellHeight=50+160*rowNum+20
                    else
                        cellHeight=50
                    end
                else
                    cellHeight=550
                end
                local tmpSize=CCSizeMake(cellWidth,cellHeight)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellWidth=self.bgSize.width-20
                local cellHeight
                if idx==0 then
                    cellHeight=230
                elseif idx==1 then
                    if pool and SizeOfTable(pool)>0 then
                        local rowNum=math.ceil(SizeOfTable(pool)/2)
                        cellHeight=50+160*rowNum+20
                    else
                        cellHeight=50
                    end
                else
                    cellHeight=550
                end

                local rect = CCRect(0, 0, 50, 50)
                local capInSet = CCRect(20, 20, 10, 10)
                local function cellClick(hd,fn,idx)
                end
                local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),cellClick)
                backSprie:setContentSize(CCSizeMake(cellWidth, 50))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,1))
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(backSprie,1)
                backSprie:setPosition(ccp(cellWidth/2,cellHeight))

                local titleLabel
                if idx==0 then
                    titleLabel=GetTTFLabel(getlocal("alienWeapon_explore_boss_detail_reward"),30)
                elseif idx==1 then
                    titleLabel=GetTTFLabel(getlocal("check_point_drop_detail"),30)
                else
                    titleLabel=GetTTFLabel(getlocal("forceInformation"),30)
                end
                titleLabel:setPosition(getCenterPoint(backSprie))
                backSprie:addChild(titleLabel,2)

                local itemTb
                if idx==0 then
                    itemTb=reward
                elseif idx==1 then
                    itemTb=pool
                else
                    itemTb=tank
                end
                for k,v in pairs(itemTb) do
                    local posX
                    local posY
                    if idx==0 or idx==1 then
                        posX=140+((k-1)%2)*250
                        posY=cellHeight-50-70-math.floor((k-1)/2)*160
                    else
                        posX=390-(math.ceil(k/3)-1)*250
                        posY=cellHeight-(((k-1)%3)*160+120)

                        local bgSp=CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
                        bgSp:setScale(100/bgSp:getContentSize().width)
                        bgSp:setPosition(ccp(posX,posY))
                        cell:addChild(bgSp)
                    end
                    if v and SizeOfTable(v)>0 then
                        local icon,iconScale=G_getItemIcon(v,100,false,nil,nil,nil,nil,nil,nil,nil,100)
                        local name=v.name or ""
                        local num=tonumber(v.num) or 0
                        if icon then
                            icon:setPosition(ccp(posX,posY))
                            cell:addChild(icon,2)

                            local str=(name)
                            if idx~=1 then
                                str=str.."("..tostring(num)..")"
                            end
                            local nameLb=GetTTFLabelWrap(str,22,CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            nameLb:setAnchorPoint(ccp(0.5,0.5))
                            nameLb:setPosition(ccp(posX,posY-75))
                            cell:addChild(nameLb,2)
                        end
                    end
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
        local cellWidth=self.bgSize.width-20
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-190),nil)
        tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
        tv:setPosition(ccp(10,100))
        self.bgLayer:addChild(tv,2)
        tv:setMaxDisToBottomOrTop(120)

        -- self:addForbidSp(self.bgLayer,size,layerNum)
    end


    --确定
    local function sureHandler()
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
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(sureMenu)


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--显示异星武器详情小面板 forBook == true  武器图鉴详情
function smallDialog:showAlienWeaponInfoDialog(size,istouch,layerNum,weapon,owner,forBook)
      local sd=smallDialog:new()
      sd:initAlienWeaponInfoDialog(size,istouch,layerNum,weapon,owner,forBook)
end

function smallDialog:initAlienWeaponInfoDialog(size,istouch,layerNum,weapon,owner,forBook)
    self.isTouch=istouch
    self.isUseAmi=true
    local function tmpFunc(...)
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size 
    
    self.bgLayer:setContentSize(size)
    self:show()
    
    local startY = size.height-20
    if owner then
      local ownerLine =LuaCCScale9Sprite:createWithSpriteFrameName("alienWeapon_ownerLine.png",CCRect(99, 46, 2, 1),tmpFunc)
      self.bgLayer:addChild(ownerLine)


      local ownerLb = GetTTFLabel(getlocal("alienWeapon_shareOwner",{owner}),24)
      ownerLb:setAnchorPoint(ccp(0.5,1))
      ownerLb:setPosition(ccp(size.width/2,startY))
      self.bgLayer:addChild(ownerLb)
      ownerLb:setColor(G_ColorEquipOrange)
      startY = startY - ownerLb:getContentSize().height - 20

      ownerLine:setContentSize(CCSizeMake(ownerLb:getContentSize().width + 150, 50))
      ownerLine:setAnchorPoint(ccp(0.5,0))
      ownerLine:setPosition(ccp(size.width/2,startY))

    end
    local startX = size.width * 0.4
    local weaponSize = 150 --武器图标大小
    local weaponIcon = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(weapon.id))
    if weaponIcon == nil then
        weaponIcon = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
    end
    weaponIcon:setPosition(ccp(startX - weaponSize/2 - 10,startY - weaponSize/2))
    weaponIcon:setScale(weaponSize/weaponIcon:getContentSize().height)
    self.bgLayer:addChild(weaponIcon)

    startY = startY - weaponSize

    -- local weaponVo = alienWeaponVoApi:getWeaponVoById(weaponID)
    local weaponCfg = alienWeaponVoApi:getWeaponCfgById(weapon.id)
    
    if forBook == nil then
      local strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(weapon.id,weapon)}),24)
      strongLb:setAnchorPoint(ccp(0,1))
      strongLb:setPosition(ccp(startX, weaponIcon:getPositionY() - 30))
      self.bgLayer:addChild(strongLb)

      local lvBg = CCSprite:createWithSpriteFrameName("alienWeapon_lvBg.png")
      self.bgLayer:addChild(lvBg)
      lvBg:setAnchorPoint(ccp(0,0.5))
      lvBg:setPosition(ccp(startX,weaponIcon:getPositionY()))

      local lvLb = GetTTFLabel(G_LV()..weapon.lv,20)
      lvLb:setAnchorPoint(ccp(0.5,0.5))
      lvLb:setPosition(getCenterPoint(lvBg))
      lvBg:addChild(lvLb)
    end

    -- 武器名称
    local nameStr = alienWeaponVoApi:getWeaponName(weapon.id,weapon.sLv)
    local weaponNameLb = GetTTFLabel(nameStr,24)
    weaponNameLb:setAnchorPoint(ccp(0,0))
    weaponNameLb:setPosition(ccp(startX,weaponIcon:getPositionY() + 30))
    self.bgLayer:addChild(weaponNameLb)
    weaponNameLb:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(weaponCfg.color)) 

    --技能信息显示
    local skillStartY = 20 
    local function nilFunc(hd,fn,idx)
    end

    local skillInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
    skillInfoLayer:setContentSize(CCSizeMake(size.width-20, 200))
    skillInfoLayer:ignoreAnchorPointForPosition(false)
    skillInfoLayer:setTouchPriority(-(layerNum-1)*20-3)
    skillInfoLayer:setAnchorPoint(ccp(0,0))
    skillInfoLayer:setPosition(ccp(10,skillStartY))
    self.bgLayer:addChild(skillInfoLayer)

    local skillStartY = skillInfoLayer:getContentSize().height
    local skillTitleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
    skillTitleBg:setAnchorPoint(ccp(0.5,1))
    skillTitleBg:setPosition(ccp(skillInfoLayer:getContentSize().width/2,skillStartY))
    skillInfoLayer:addChild(skillTitleBg)

    local skillTitleLb=GetTTFLabel(getlocal("alienWeapon_skill"),28)
    skillTitleLb:setAnchorPoint(ccp(0.5,0.5))
    skillTitleLb:setPosition(ccp(skillInfoLayer:getContentSize().width/2,skillStartY-skillTitleBg:getContentSize().height/2))
    skillInfoLayer:addChild(skillTitleLb)
    
    skillStartY = skillStartY-skillTitleBg:getContentSize().height - 10 
    if weaponCfg.skill then
        local skillName = GetTTFLabelWrap(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weapon.sLv),25,CCSizeMake(skillInfoLayer:getContentSize().width - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        skillName:setAnchorPoint(ccp(0,1))
        skillName:setPosition(ccp(20, skillStartY))
        skillInfoLayer:addChild(skillName)

        skillStartY = skillStartY+skillName:getContentSize().height + 10

        local skillDescTv,skillDescLb= G_LabelTableView(CCSizeMake(skillInfoLayer:getContentSize().width - 40,skillInfoLayer:getContentSize().height - 90),alienWeaponVoApi:getWeaponSkillDesc(weaponCfg.skill,weapon.sLv),25,kCCTextAlignmentLeft,G_ColorBlue)
        skillDescTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
        skillDescTv:setMaxDisToBottomOrTop(70)
        skillDescTv:setPosition(ccp(20,5))
        skillInfoLayer:addChild(skillDescTv)
    else
        local noSkillDesc = GetTTFLabelWrap(getlocal("alienWeapon_wear_noSkill"),25,CCSizeMake(skillInfoLayer:getContentSize().width - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        noSkillDesc:setAnchorPoint(ccp(0.5,1))
        noSkillDesc:setPosition(ccp(skillInfoLayer:getContentSize().width/2, skillStartY))
        skillInfoLayer:addChild(noSkillDesc)
        noSkillDesc:setColor(G_ColorRed)
    end

    local addPropStartY = startY - 10
    
    local attStartY = skillInfoLayer:getPositionY() + skillInfoLayer:getContentSize().height + 10

    local attInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
    attInfoLayer:setContentSize(CCSizeMake(size.width-20, addPropStartY - attStartY))
    attInfoLayer:ignoreAnchorPointForPosition(false)
    attInfoLayer:setTouchPriority(-(layerNum-1)*20-4)
    attInfoLayer:setAnchorPoint(ccp(0,0))
    attInfoLayer:setPosition(ccp(10,attStartY))
    self.bgLayer:addChild(attInfoLayer)

     
    attStartY =  attInfoLayer:getContentSize().height
    local titleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,attStartY))
    attInfoLayer:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("alienWeapon_addPro"),28)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(attInfoLayer:getContentSize().width/2,attStartY-titleBg:getContentSize().height/2))
    attInfoLayer:addChild(titleLb)

    attStartY = attStartY-titleBg:getContentSize().height - 10

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(weapon.id)
            if weaponAttUpCfg then
              return math.ceil(SizeOfTable(weaponAttUpCfg)/2)
            end
            return 1
        elseif fn=="tableCellSizeForIndex" then
           return  CCSizeMake(size.width - 60,80)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local cellWidth = self.bgLayer:getContentSize().width-60
            local cellHeight = 80
            local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(weapon.id,true)
            if weaponAttUpCfg then
              local attIndex,attCfg
                for k=1,2 do
                      attIndex = idx * 2 + k
                      attCfg = weaponAttUpCfg[attIndex]
                      if attCfg then
                          -- 描述文字
                          local detailStr = getlocal(attCfg[4])

                          -- 属性图标
                          local function iconClick()
                          end
                          local attackSp = LuaCCSprite:createWithSpriteFrameName(attCfg[3],iconClick)
                          local iconScale= 50/attackSp:getContentSize().width
                          attackSp:setAnchorPoint(ccp(0,0.5))
                          attackSp:setPosition(ccp(60 + (cellWidth - 80)/2 * (k-1),cellHeight/2))
                          attackSp:setScale(iconScale)
                          attackSp:setTouchPriority(-(layerNum-1)*20-4)
                          cell:addChild(attackSp)

                          -- 加成文字  GetTTFLabelWrap
                          local detailLb=GetTTFLabel(detailStr,20)
                          detailLb:setAnchorPoint(ccp(0,0))
                          detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2+4))
                          cell:addChild(detailLb)

                          local attLb
                          if attCfg[1] == "arp" or attCfg[1] == "armor" then 
                            attLb=GetTTFLabel("+"..alienWeaponVoApi:getAttValueByType(weapon.id,attCfg[1],weapon),20)
                          else
                            attLb=GetTTFLabel("+"..(alienWeaponVoApi:getAttValueByType(weapon.id,attCfg[1],weapon)*100).."%",20)
                          end
                          attLb:setAnchorPoint(ccp(0,1))
                          attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2-4))
                          cell:addChild(attLb)
                      end
                end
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

    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(attInfoLayer:getContentSize().width,attStartY),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,5))
    tv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    tv:setMaxDisToBottomOrTop(100)
    attInfoLayer:addChild(tv)
      
    local function touchDialog()
        if tv:getIsScrolled()==true then
            do return end
        end
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end          
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    -- self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    -- self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:setBSwallowsTouches(true) --屏蔽底层响应
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
end


function smallDialog:showGoogleControllerDialog(size,istouch,layerNum)
    local sd=smallDialog:new()
    sd:initGoogleControllerDialog(size,istouch,layerNum)
end
function smallDialog:initGoogleControllerDialog(size,istouch,layerNum)
    self.isTouch=istouch
    self.isUseAmi=true
    local function tmpFunc(...)
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    self.bgLayer:setContentSize(size)
    self:show()
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
     -- 添加titlenameLabel
    local titleLb = GetTTFLabel(getlocal("google_controller"),25)
    titleLb:setAnchorPoint(ccp(0,1))
    -- titleLb:setColor(heroVoApi:getHeroColor(heroVo.productOrder))
    titleLb:setPosition(ccp(10,size.height-20))
    self.bgLayer:addChild(titleLb)

    --google成就
    local function showGoogleAchievement()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_googleShowAchievement()
        self:close()
    end
    local GoogleAchievementItem=GetButtonItem("GoogleAchievement.png","GoogleAchievement_down.png","GoogleAchievement_down.png",showGoogleAchievement,nil,nil,nil)
    local GoogleAchievementMenu=CCMenu:createWithItem(GoogleAchievementItem);
    GoogleAchievementMenu:setPosition(ccp(size.width/4,size.height/2-20))
    GoogleAchievementMenu:setTouchPriority(-(layerNum-1)*20-4);
    self.bgLayer:addChild(GoogleAchievementMenu)

    --google成就排行
    local function showGoogleAchievementRank()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_googleShowLeaderboard()
        self:close()
    end
    local GoogleAchievementRankItem=GetButtonItem("GoogleRank.png","GoogleRank_down.png","GoogleRank_down.png",showGoogleAchievementRank,nil,nil,nil)
    local GoogleAchievementRankMenu=CCMenu:createWithItem(GoogleAchievementRankItem);
    GoogleAchievementRankMenu:setPosition(ccp(size.width/4*3,size.height/2-20))
    GoogleAchievementRankMenu:setTouchPriority(-(layerNum-1)*20-4);
    self.bgLayer:addChild(GoogleAchievementRankMenu)



    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setBSwallowsTouches(true) --屏蔽底层响应
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
end


function smallDialog:showFansForumsDialog(size,istouch,layerNum)
    local sd=smallDialog:new()
    sd:initFansForumsDialog(size,istouch,layerNum)
end
function smallDialog:initFansForumsDialog(size,istouch,layerNum)
    self.isTouch=istouch
    self.isUseAmi=true
    local function tmpFunc(...)
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    self.bgLayer:setContentSize(size)
    self:show()
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end

    --movga论坛
    local function openForum()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local ForumTb = {["de"]="https://forum.movga.com/forumdisplay.php?fid=13",["en"]="https://forum.movga.com/forumdisplay.php?fid=62",["fr"]="https://forum.movga.com/forumdisplay.php?fid=37",["nl"]="https://forum.movga.com/forumdisplay.php?fid=62",["es"]="https://forum.movga.com/forumdisplay.php?fid=121"}
        local forumUrl = ""
        if ForumTb[G_getCurChoseLanguage()]~=nil then
          forumUrl=ForumTb[G_getCurChoseLanguage()]
        end
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]=G_getIsMustHttps(forumUrl)
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        -- self:close()
    end
    local ForumItem=GetButtonItem("movga_ForumIcon.png","movga_ForumIcon_Down.png","movga_ForumIcon_Down.png",openForum,nil,nil,nil)
    local ForumMenu=CCMenu:createWithItem(ForumItem);
    ForumMenu:setPosition(ccp(size.width/4,size.height/2+20))
    ForumMenu:setTouchPriority(-(layerNum-1)*20-4);
    -- self.bgLayer:addChild(ForumMenu)

    local ForumLb = GetTTFLabel(getlocal("movga_forum_name"),25)
    ForumLb:setAnchorPoint(ccp(0.5,0))
    ForumLb:setPosition(ccp(size.width/4,30))
    -- self.bgLayer:addChild(ForumLb)

    local function openFans()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local fansTb = {["de"]="https://www.facebook.com/MovgaGames/",["en"]="https://www.facebook.com/Fleet-Command-Community-1031621846888283",["fr"]="https://www.facebook.com/Flotte-Commandant-326970364318662/",["nl"]="https://www.facebook.com/pg/Vloten-Commando-1674104659518613",["es"]="https://www.facebook.com/MovgaFlotaComando/"}
        local fansUrl = ""
        if fansTb[G_getCurChoseLanguage()]~=nil then
          fansUrl=fansTb[G_getCurChoseLanguage()]
        end
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]=G_getIsMustHttps(fansUrl)
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local FansItem=GetButtonItem("movga_FansIcon.png","movga_FansIcon_Down.png","movga_FansIcon_Down.png",openFans,nil,nil,nil)
    local FansMenu=CCMenu:createWithItem(FansItem);
    FansMenu:setPosition(ccp(size.width*0.5,size.height/2+20))
    FansMenu:setTouchPriority(-(layerNum-1)*20-4);
    self.bgLayer:addChild(FansMenu)

    local FansLb = GetTTFLabel(getlocal("movga_fans_name"),25)
    FansLb:setAnchorPoint(ccp(0.5,0))
    FansLb:setPosition(ccp(size.width*0.5,30))
    self.bgLayer:addChild(FansLb)


    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-3)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(100)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setBSwallowsTouches(true) --屏蔽底层响应
    self:userHandler()
    sceneGame:addChild(self.dialogLayer,layerNum)
end



-- 添加通用的深蓝色纹理背景(注意：此背景在异星武器的局部plist，所以仅限异星武器使用)
function smallDialog:addCommonBlueBg(parent,size)
    local panelLineBg = CCSprite:createWithSpriteFrameName("explore_diff_bg.jpg")
    panelLineBg:setAnchorPoint(ccp(0.5,0))
    panelLineBg:setScaleX((size.width-18)/panelLineBg:getContentSize().width)
    panelLineBg:setScaleY((size.height-85)/panelLineBg:getContentSize().height)
    panelLineBg:setPosition(ccp(size.width/2, 5))
    parent:addChild(panelLineBg)
end



function smallDialog:showBuyPropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    local sd=smallDialog:new()
    local dialog=sd:initBuyPropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    return sd
end
function smallDialog:initBuyPropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    self.isTouch=nil
    self.isUseAmi=isuseami

    self.type="buyPropsDialog"

    self.itemCost = costTb
    self.itemCostLb = {}
    self.activityDiscountLb = nil

    if useNum and useNum > 0 then
      self.useNum=useNum
    else
      self.useNum=1
    end
    

    if costTb and SizeOfTable(costTb) > 1 then
      size.height = size.height + (SizeOfTable(costTb) - 1) * 40
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(self.bgSize.width-33,self.bgSize.height-33)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,2)
    
    self.maxNum = 0
    if buyItem and costTb then
        if maxNum and maxNum > 0 then
          self.maxNum=maxNum
        end

        local sprite=G_getItemIcon(buyItem,100)
        if sprite then
            sprite:setAnchorPoint(ccp(0,0.5))
            sprite:setPosition(25,size.height-160)
            dialogBg:addChild(sprite,2)
        end

        local nameLb=GetTTFLabelWrap(buyItem.name,G_t4,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(ccp(25,size.height-65))
        dialogBg:addChild(nameLb,1)
        -- nameLb:setColor(G_ColorGreen)
        
        local descLb=GetTTFLabelWrap(getlocal(buyItem.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(140,size.height-160))
        dialogBg:addChild(descLb,1)

        

        local startY = 85
        for k,v in pairs(costTb) do
          startY = startY + 40

          local cost = 9999999
          if type(v) == "string" then
            local typeAndId=Split(v,"_")
            local pType = typeAndId[1]
            local id = typeAndId[2]
            if pType == "alienStone" then
              cost = alienWeaponStoneVoApi:getShopItemTotalCost(id,self.useNum)
            end
          else
            cost = self.useNum * v
          end
          local costLb=GetTTFLabel(FormatNumber(cost),25)
          costLb:setAnchorPoint(ccp(0.5,0.5))
          costLb:setPosition(ccp(size.width/2,startY))
          dialogBg:addChild(costLb)
          self.itemCostLb[k] = costLb

          local picStr
          local iconSize = 33
          local isEnought = false
          if k == "gem" then
            if (playerVoApi:getGems() >= cost)then
              isEnought = true
            end
            picStr = "IconGold.png"
          else
            local typeAndId=Split(k,"_")
            if typeAndId and SizeOfTable(typeAndId) == 2 then
              local pType = typeAndId[1]
              local id = typeAndId[2]
              if pType == "accessoryI" then
                local shopProps = accessoryVoApi:getShopPropNum()
                if shopProps[id] >= cost then
                  isEnought = true
                end
                if(id=="p8")then
                  picStr="accessoryP8_1.png"
                elseif(id=="p9")then
                  picStr="accessoryP9_1.png"
                elseif id == "p10" then
                  picStr="accessoryP10_1.png"
                end
              elseif pType == "tender" and id == "exp" then
                if tenderVoApi:getExp() >= cost then
                  isEnought = true
                end
                picStr = "tender_exp_icon.png"
                iconSize = 45
              elseif pType == "alienStone" then
                local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(tonumber(id))
                if hasCoinNum >= cost then
                  isEnought = true
                end
                picStr = "alien_stone_prop_"..id..".png"
              elseif pType == "bestMixer" and id == "mixCoin" then
                  local hasCoinNum = bestMixerVoApi:getMyMixCoin()
                  if hasCoinNum >= cost then
                      isEnought = true
                  end
                  picStr = "bestMixerShopIcon.png" 
              else
                local name,pic,desc,id2,index,eType,equipId,iconbg,mpic = getItem(id,pType,v)
                picStr = pic
                if pType == "u" then
                  if id == "r4" and playerVoApi:getR4() >= cost then
                    isEnought = true
                  end
                elseif pType == "p" then
                  if bagVoApi:getItemNumId(id2) >= cost then
                    isEnought = true
                  end
                end
              end
            end
          end
          if isEnought == false then
            costLb:setColor(G_ColorRed)
          else
            costLb:setColor(G_ColorWhite)
          end
          
          if picStr then
            local costIcon=CCSprite:createWithSpriteFrameName(picStr)
            costIcon:setAnchorPoint(ccp(1,0.5))
            costIcon:setPosition(ccp(-2,costLb:getContentSize().height/2))
            costLb:addChild(costIcon)
            costIcon:setScale(iconSize/costIcon:getContentSize().width)
          end

          if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and buyItem.type=="p" and buyItem.key=="p1")then
            local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(ccp(costLb:getPositionX()-15,costLb:getPositionY()))
            dialogBg:addChild(lineSp,2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(1.4)

            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
            gemIcon:setPosition(ccp(costLb:getPositionX()+60,costLb:getPositionY()));
            dialogBg:addChild(gemIcon,2)

            local lbPrice=GetTTFLabel(v*acMedalVoApi:getAcVo().discount,25)
            lbPrice:setPosition(costLb:getPositionX()+80,costLb:getPositionY())
            lbPrice:setAnchorPoint(ccp(0,0.5));
            dialogBg:addChild(lbPrice,2)
            self.activityDiscountLb = lbPrice
          end

        end

        local height=startY + 75
        local numBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
        numBg:setPosition(ccp(size.width/2+20,height))
        numBg:setScaleY(100/numBg:getContentSize().height)
        numBg:setScaleX(size.width/numBg:getContentSize().width)
        dialogBg:addChild(numBg)

        
        self.numLb=GetTTFLabel(getlocal("scheduleChapter",{self.useNum,self.maxNum}),G_t9)
        self.numLb:setAnchorPoint(ccp(0.5,0.5))
        self.numLb:setPosition(ccp(size.width/2,height))
        dialogBg:addChild(self.numLb,1)


        local scale=1
        
        self.reduceSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
        self.reduceSp1:setAnchorPoint(ccp(0.5,0.5))
        self.reduceSp1:setPosition(ccp(150,height))
        self.reduceSp1:setScale(scale)
        dialogBg:addChild(self.reduceSp1,1)
        self.reduceSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
        self.reduceSp2:setAnchorPoint(ccp(0.5,0.5))
        self.reduceSp2:setPosition(ccp(150,height))
        self.reduceSp2:setScale(scale)
        dialogBg:addChild(self.reduceSp2,1)
        
        self.increaseSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
        self.increaseSp1:setAnchorPoint(ccp(0.5,0.5))
        self.increaseSp1:setPosition(ccp(size.width-150,height))
        self.increaseSp1:setRotation(180)
        self.increaseSp1:setScale(scale)
        dialogBg:addChild(self.increaseSp1,1)
        self.increaseSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
        self.increaseSp2:setAnchorPoint(ccp(0.5,0.5))
        self.increaseSp2:setPosition(ccp(size.width-150,height))
        self.increaseSp2:setRotation(180)
        self.increaseSp2:setScale(scale)
        dialogBg:addChild(self.increaseSp2,1)

        self.reduceSp1:setVisible(false)
        self.reduceSp2:setVisible(true)
        self.increaseSp1:setVisible(true)
        self.increaseSp2:setVisible(false)

        if useNum and useNum > 0 and useNum~=1 then
          self.reduceSp1:setVisible(true)
          self.reduceSp2:setVisible(false)
        end


        local function maxNumHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self.useNum=self.maxNum
            self.numLb:setString(getlocal("scheduleChapter",{self.useNum,self.maxNum}))
            for k,v in pairs(self.itemCost) do
              local costLb = self.itemCostLb[k]
              if costLb then
                  local cost = 9999999
                  if type(v) == "string" then
                    local typeAndId=Split(v,"_")
                    local pType = typeAndId[1]
                    local id = typeAndId[2]
                    if pType == "alienStone" then
                      cost = alienWeaponStoneVoApi:getShopItemTotalCost(id,self.useNum)
                    end
                  else
                    cost = self.useNum * v
                  end
                  costLb:setString(FormatNumber(cost))
                  if(self.activityDiscountLb)then
                    self.activityDiscountLb:setString(math.floor(cost * acMedalVoApi:getAcVo().discount))
                  end
                  local isEnought = false
                  if k == "gem" then
                    if (playerVoApi:getGems() >= cost)then
                      isEnought = true
                    end
                  else
                    local typeAndId=Split(k,"_")
                    if typeAndId and SizeOfTable(typeAndId) == 2 then
                      local pType = typeAndId[1]
                      local id = typeAndId[2]
                      if pType == "accessoryI" then
                        local shopProps = accessoryVoApi:getShopPropNum()
                        if shopProps[id] >= cost then
                          isEnought = true
                        end
                      elseif pType == "u" then
                        if id == "r4" and playerVoApi:getR4() >= cost then
                          isEnought = true
                        end
                      elseif pType == "p" then
                        id=tonumber(id) or tonumber(RemoveFirstChar(id))
                        if bagVoApi:getItemNumId(id) >= cost then
                          isEnought = true
                        end
                      elseif pType == "tender" then
                        if id == "exp" and tenderVoApi:getExp() >= cost then
                          isEnought = true
                        end
                      elseif pType == "alienStone" then
                        local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(tonumber(id))
                        if hasCoinNum >= cost then
                          isEnought = true
                        end
                      elseif pType == "bestMixer" and id == "mixCoin" then
                          local hasCoinNum = bestMixerVoApi:getMyMixCoin()
                          if hasCoinNum >= cost then
                              isEnought = true
                          end
                          picStr = "bestMixerShopIcon.png" 
                      end
                    end
                  end
                  if isEnought == false then
                    costLb:setColor(G_ColorRed)
                  else
                    costLb:setColor(G_ColorWhite)
                  end
              end
            end
            self.reduceSp1:setVisible(true)
            self.reduceSp2:setVisible(false)
            self.increaseSp1:setVisible(false)
            self.increaseSp2:setVisible(true)
        end
        local maxNumItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",maxNumHandler,2,getlocal("prop_use_max_num"),30)
        maxNumItem:setScale(0.6)
        local maxNumMenu=CCMenu:createWithItem(maxNumItem)
        maxNumMenu:setPosition(ccp(size.width-70,height))
        maxNumMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(maxNumMenu,1)

    
        local function buyHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if callback then
                callback(self.useNum)
            end
            self:close()
        end
        local buyBtnSize=25
        if G_getCurChoseLanguage()=="ru" then
            buyBtnSize=22
        end
        btnStr=btnStr or getlocal("buy")
        local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,2,btnStr,buyBtnSize)
        local buyMenu=CCMenu:createWithItem(buyItem)
        buyMenu:setPosition(ccp(size.width/2,60))
        buyMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(buyMenu,1)


        local function touchLayerHandler(eventType,x,y,touch)
            if eventType=="began" then
                -- print("eventType",eventType,x,y,touch)
                local reduceWidth,reduceHeight=self.reduceSp1:getContentSize().width*scale,self.reduceSp1:getContentSize().height*scale
                local increaseWidth,increaseHeight=self.increaseSp1:getContentSize().width*scale,self.increaseSp1:getContentSize().height*scale
                local reduceX,reduceY=self.reduceSp1:getPosition()
                local increaseX,increaseY=self.increaseSp1:getPosition()
                local rx=(G_VisibleSizeWidth-size.width)/2+reduceX
                local ry=(G_VisibleSizeHeight-size.height)/2+reduceY
                local ix=G_VisibleSizeWidth-rx
                local iy=ry

                if x>rx-reduceWidth/2 and x<rx+reduceWidth/2 and y>ry-reduceHeight/2 and y<ry+reduceHeight/2 then
                    self.isAdd=false
                    self.fastTickIndex=0
                    base:addNeedRefresh(self)
                elseif x>ix-increaseWidth/2 and x<ix+increaseWidth/2 and y>iy-increaseHeight/2 and y<iy+increaseHeight/2 then
                    self.isAdd=true
                    self.fastTickIndex=0
                    base:addNeedRefresh(self)
                end
                return true
            elseif eventType=="moved" then
                -- base:removeFromNeedRefresh(self)
            elseif eventType=="ended"  then
                base:removeFromNeedRefresh(self)
            end
        end
        local touchLayer=CCLayer:create()
        self.dialogLayer:addChild(touchLayer,5)
        touchLayer:setTouchEnabled(true)
        touchLayer:registerScriptTouchHandler(touchLayerHandler,false,-(layerNum-1)*20-5,false)
        local rect=size
        touchLayer:setContentSize(rect)
        touchLayer:setPosition(getCenterPoint(self.dialogLayer))

        
    end





    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:shareSelectDialog(bgSrc,size,inRect,isuseami,layerNum,selectTb)
      local sd=smallDialog:new()
      local dialog=sd:initShareSelectDialog(bgSrc,size,inRect,isuseami,layerNum,selectTb)
      return sd
end
function smallDialog:initShareSelectDialog(bgSrc,size,inRect,isuseami,layerNum,selectTb)
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    local space=100
    self.bgLayer=dialogBg
    -- self.bgSize=size
    local selectNum=SizeOfTable(selectTb) or 0
    self.bgSize=CCSizeMake(size.width,200+selectNum*space)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local tSize=40
    if G_isLongLanguage()==true then
      tSize=20
    end
    local titleLb=GetTTFLabel(getlocal("alliance_send_report"),tSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

    local heightTb=G_getIconSequencePosx(2,space,self.bgSize.height/2+45,selectNum)
    for k,v in pairs(selectTb) do
        if v and v.btn and v.btnDown then
            local btnSp,btnDownSp=v.btn,v.btnDown
            local lbStr,lbSize="",0
            if v.lbStr and v.lbSize then
                lbStr,lbSize=v.lbStr or "",v.lbSize or 0
            end
            local tag=1
            if v.tag then
                tag=v.tag
            end
            local function sendHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if v.callback~=nil then
                    v.callback(tag,object)
                end
                self:close()
            end
            local sendItem=GetButtonItem(v.btn,v.btnDown,v.btnDown,sendHandler,tag,lbStr,lbSize)
            local sendMenu=CCMenu:createWithItem(sendItem)
            sendMenu:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-heightTb[k]))
            sendMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(sendMenu)
        end
    end

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end
-- rankingRise：军事演习名次上升(number)
function smallDialog:initBattleResultDialogNew(bgSrc,size,fullRect,inRect,isVictory,callBack,isuseami,layerNum,award,resultStar,isFuben,battleType,initialData,demage,ptb)
    
    local award1 = G_clone(award)
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and chapterTaskVoApi:getCurIdx() == "otherStep" and taskCfg and taskCfg.index == 2 then
        chapterTaskVoApi:stopCurStep()
        chapterTaskVoApi:setCurIdx("otherStep")
        chapterTaskGuide:toNextStep({index=2},nil,18,nil)
    end
    self.isTouch=nil
    self.isUseAmi=isuseami
    if newGuidMgr and newGuidMgr:isNewGuiding()==true then
        ptb = {}
        ptb.fw = 1
        ptb.lv = 1
    end
    
    ---------------处理首杀奖励------------------
    if ptb and ptb.fw == 1 then
    -- if true then
        if ptb and ptb.lv and checkPointCfg and checkPointCfg[ptb.lv] and checkPointCfg[ptb.lv].firstKExp then
        -- if true then
            -- for k,v in pairs(award) do
            --     if v.key=="exp" and v.num < checkPointCfg[ptb.lv].firstKExp then
            --         v.num = v.num + checkPointCfg[ptb.lv].firstKExp
            --     end
            -- end
            for k,v in pairs(award1) do
                if v.key=="exp" and v.num > checkPointCfg[ptb.lv].firstKExp then
                    v.num = v.num - checkPointCfg[ptb.lv].firstKExp
                end
            end
            local addAward = FormatItem({u={{exp=checkPointCfg[ptb.lv].firstKExp,index=1}}})[1]
            table.insert(award1,1,addAward)
        end
    end
    ---------------处理首杀奖励------------------

    -- 标记自己为结算面板
    self.dialogNameStr = "battleResult"

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    -- 奖励的数量
    local awardNum = 0
    if award1 then
        awardNum = SizeOfTable(award1)
    end
    -- 是否提示提高战力的图标
    local showGoStrong = false
    if battleType and battleType == 45 then
    elseif isVictory==false and awardNum<=0 then
        showGoStrong = true
    end
    -- 需要显示的奖励或者变强数据
    local showDataTb = {}
    -- 显示变强
    if showGoStrong==true then
        require "luascript/script/game/gamemodel/player/powerGuideVoApi"
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/powerGuid/powerGuidImages.plist")
        -- 显示变强，则肯定无奖励
        awardNum = 0
        -- 获取需要显示的变强类型
        local needShowType = powerGuideVoApi:getClassTb()
        local tb
        local vo
        if battleType==G_FIGHT_TYPE_LLDJ then
            needShowType=acLldjVoApi:getFightResultFailTb()
        elseif battleType==G_FIGHT_TYPE_MECHAGAME then
            needShowType={powerGuideVoApi.CLASS_mecha}
        end
        for k,v in pairs(needShowType) do 
            -- 获取变强数据
            tb = powerGuideVoApi:getClassContentData(v)
            vo = {}
            vo.name = tb[1] -- 名字
            vo.pic = "powerGuid_icon"..v.."_0.png" -- 图标
            vo.bar = tonumber(tb[3])*100 -- 百分比
            vo.class = tonumber(v)
            if vo.bar<100 then -- 不满100才加入提示
                table.insert(showDataTb,vo)
                awardNum = awardNum + 1
            end
        end 
    else
        showDataTb = G_clone(award1) or {}
    end

    -- 需要先计算出结算面板的高度
    -- 底部按钮的容器高度
    local btnBgHeight = 120
    local isShowFeed = false
    if battleType and battleType == 45 then
    elseif isVictory==true and resultStar==3 and newGuidMgr:isNewGuiding()==false then
    -- elseif true then
        if G_isShowShareBtn()==true then
            btnBgHeight = btnBgHeight + 20
            isShowFeed = true
            local state,taskCfg,step = chapterTaskVoApi:getGuideState()
            if state and state ~= "false" and chapterTaskVoApi:getCurIdx() == "otherStep" and taskCfg and taskCfg.index == 2 then
                chapterTaskVoApi:stopCurStep()
                chapterTaskVoApi:setCurIdx("otherStep")
                chapterTaskGuide:toNextStep({index=2},nil,22,nil)
            end
        end
    end
    -- 底部按钮一排显示4个
    local btnMaxNum = 4
    -- 奖励信息或变强按钮的容器高度
    local awardHeight = 0
    local iconSize = 90 -- 奖励icon的尺寸
    local topSpaceHeight = 65 -- 顶端给标题预留的高度
    local centerSpaceHeight = 65 -- 中间给道具名称预留的高度
    if awardNum>btnMaxNum then
        awardHeight = topSpaceHeight + iconSize + centerSpaceHeight + iconSize + 60
    else
        awardHeight = topSpaceHeight + iconSize + 50
    end
    -- 战损数据上方间隔
    local battleSpaceHeight = 25
    -- 前头文字快递
    local headFontWidth = 200
    -- 一行战斗数据的高度
    local infoCellHeight = 38
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        infoCellHeight = infoCellHeight*2
    end
    -- 战损数据的容器高度 = 战损数据上方间隔 + 战斗数据的高度(损兵率与总伤害值) + 15的下间隔
    local battleDataHeight = battleSpaceHeight+infoCellHeight*2+10
    if initialData and initialData.shamRankChange~=nil then
        battleDataHeight = battleDataHeight + infoCellHeight
    end
    -- 40为面板标题的高度
    size = CCSizeMake(size.width,40+btnBgHeight+awardHeight+battleDataHeight)
    if battleType==G_FIGHT_TYPE_LLDJ and isVictory==true then
        size=CCSizeMake(size.width,40+320)
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,function()end)
    dialogBg:setOpacity(0)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self.dialogLayer:addChild(self.bgLayer,1)

    -- 参数空，战败
    if isVictory==nil then
        isVictory = false
    end

    -- 公共的特殊化处理
    self:userHandler()

    -- 面板标题
    local isVictoryLabel 
    if award and SizeOfTable(award)>0 then
        isVictoryLabel=GetTTFLabel(getlocal("fight_award"),G_t8)
    else
        isVictoryLabel=GetTTFLabel(getlocal("fight_award")..getlocal("fight_content_null"),G_t8)
    end
    -- 如果是副本失败了，则显示失败
    if isVictory==false then
        isVictoryLabel:setString(getlocal("fight_content_result_defeat"))
    else
         if battleType==G_FIGHT_TYPE_LLDJ then
              isVictoryLabel:setString(getlocal("fight_content_result_win"))
         end
    end
    isVictoryLabel:setAnchorPoint(ccp(0.5,0.5))
    isVictoryLabel:setPosition(ccp(size.width/2,self.bgSize.height-25))
    self.bgLayer:addChild(isVictoryLabel,1)

    if battleType==G_FIGHT_TYPE_4TH then
        if initialData.data.report.r and initialData.data.report.r.hglx then
            local num=initialData.data.report.r.hglx.hglx_s1
            G_addLb(self.bgLayer, ccp(size.width*0.5,90), getlocal("ac_hglx_lb35",{num}), 22, {anchorCcp=ccp(0.5,0), fColor=G_ColorYellow})
        end
    end

    -- 关闭通用逻辑
    local function commondCloseFunc(isRemove)
        if callBack then
             callBack()
        end
        -- 巅峰竞技场不显示道具奖励
        if award and battleType~=G_troopType_peakArena2 and battleType~=G_FIGHT_TYPE_ETJTB then
          local tipReward=playerVoApi:getTrueReward(award)
          G_showRewardTip(tipReward,true,nil)
        end
        self:realClose()
        if isRemove==true then
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/powerGuid/powerGuidImages.plist")
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/powerGuid/powerGuidImages.pvr.ccz")
        end
    end

    local showDataTv = nil
    -- 所有操作的方法
    local function operateHandler(object,name,tag)
        if G_checkClickEnable()==false then
            do return end
        end
        -- 跳转的层级
        local dlayerNum=20
        if tag==99 then
            --"修理舰队"
            require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
            local td=tankDefenseDialog:new(dlayerNum,true,true)
            local tbArr={}--{getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("repair"),true,dlayerNum)
            -- td:tabClick(2)
            sceneGame:addChild(dialog,dlayerNum)
            if award then
              local tipReward=playerVoApi:getTrueReward(award)
              G_showRewardTip(tipReward,true,nil)
            end
        else
            if showDataTv and showDataTv:getScrollEnable()==true and showDataTv:getIsScrolled()==false then
                local function closeAllDialog()
                    G_closeAllCommonDialog()
                end
                local classIdx = tag-100
                playerVoApi:showPowerGuideDialog(dlayerNum,classIdx,closeAllDialog)
            end
        end
        commondCloseFunc(tag==99)
    end

    -- 显示战损信息
    local function showBattleDataInfoHandler()
        
        -- 计算此次战斗的总伤害值
        -- battleData:战斗数据
        -- userName:需要计算谁的总伤害
        local function computeTotalHurtHandler(battleData,userName)
            if battleData==nil or userName==nil then
                return 0,0
            end
            -- 两个对战玩家数据
            local plyaerData = battleData.p
            -- 两个人总伤害数据
            local damageData = battleData.d.stats~=nil and battleData.d.stats.dmg or {}
            -- 两个人总伤亡数据
            local loseData = battleData.d.stats~=nil and battleData.d.stats.loss or {}
            if SizeOfTable(damageData)<1 or SizeOfTable(loseData)<1 then
                return 0,0
            end
            -- 后端传的舰队数数组内，玩家数据的idx
            local userIdx = 1
            -- 后端传的总伤害与总伤亡数组内，玩家数据的index
            local numIdx = 1
            if plyaerData and type(plyaerData)=="table" then
                for k,v in pairs(plyaerData) do
                    if type(v)=="table" and v[1]==userName then
                        userIdx = k
                        if v[3]==1 then
                            numIdx = 1
                        else
                            numIdx = 2
                        end
                    end
                end
            end
            -- 伤害返回值
            local hurtNum = tonumber(damageData[numIdx]) or 0
            -- 战损率
            local losePer = tonumber(loseData[numIdx]) or 0
            -- 玩家上阵舰船数量
            local totalShipNum = 0
            -- 遍历对阵舰队
            for k,v in pairs(battleData.t) do
                -- 找到玩家的舰队
                if k==userIdx then
                    for kk,vv in pairs(v) do
                        if vv[2] then
                            totalShipNum = totalShipNum + tonumber(vv[2])
                        end
                    end
                end
            end
            if totalShipNum>0 and losePer>0 then
                losePer = string.format("%0.2f",losePer/totalShipNum*100).."%"
            elseif losePer<0 then
                losePer = 0
            end
            return losePer,hurtNum
        end
        -- 获得战损率，总伤害值
        local losePercent,totalHurtNum = computeTotalHurtHandler(initialData.data.report,playerVoApi:getPlayerName())
        if initialData and initialData.isAllianceBoss==true then
            if isVictory==true then
                losePercent = 0
            else
                losePercent = "100%"
            end
            if initialData.totalHurtNum then
                totalHurtNum = initialData.totalHurtNum
            end
        end
        
        -- 容器
        local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        infoBgSp:setContentSize(CCSizeMake(self.bgSize.width,battleDataHeight))
        infoBgSp:setPosition(ccp(self.bgSize.width/2,btnBgHeight+awardHeight+battleDataHeight/2))
        infoBgSp:setOpacity(0)
        self.bgLayer:addChild(infoBgSp,1)  
        
        -- 起始y坐标
        local infoPosY = battleDataHeight-battleSpaceHeight-infoCellHeight/2

        -- 一行战斗数据的宽度
        local infoCellWidth = self.bgSize.width-140
        -- 文字大小
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 23
        end

        -- 损兵率 修理舰船按钮
        local function gotoRepairTanksHandler()
            operateHandler(nil,nil,99)
        end
        -- 普通状态
        local damageRateBgSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(236,15,2,2),function()end)
        damageRateBgSp1:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        damageRateBgSp1:setOpacity(0)
        -- goto图标
        local gotoSp1 = CCSprite:createWithSpriteFrameName("fleet_slot_left_flag.png")
        gotoSp1:setAnchorPoint(ccp(1,0.5))
        gotoSp1:setPosition(ccp(infoCellWidth,infoCellHeight/2))
        damageRateBgSp1:addChild(gotoSp1,1)
        -- 按下状态
        local damageRateBgSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(236,15,2,2),function()end)
        damageRateBgSp2:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        -- goto图标
        local gotoSp2 = CCSprite:createWithSpriteFrameName("fleet_slot_left_flag_down.png")
        gotoSp2:setAnchorPoint(ccp(1,0.5))
        gotoSp2:setPosition(ccp(infoCellWidth,infoCellHeight/2))
        damageRateBgSp2:addChild(gotoSp2,1)
        -- 禁用状态
        local damageRateBgSp3 = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(236,15,2,2),function()end)
        damageRateBgSp3:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        damageRateBgSp3:setOpacity(0)
        -- 按钮item
        local damageRateItem = CCMenuItemSprite:create(damageRateBgSp1,damageRateBgSp2,damageRateBgSp3)
        damageRateItem:registerScriptTapHandler(gotoRepairTanksHandler)
        damageRateItem:setPosition(ccp(self.bgSize.width/2,infoPosY))
        -- 禁用按钮
        damageRateItem:setEnabled(false)
        local damageRateMenu = CCMenu:createWithItem(damageRateItem)
        damageRateMenu:setPosition(ccp(0,0))
        damageRateMenu:setTouchPriority(-(layerNum-1)*20-4)
        infoBgSp:addChild(damageRateMenu,1)
        -- 损兵率文字
        local damageRateFontLb = GetTTFLabelWrap(getlocal("new_result_damage_rate_font"),G_t5,CCSizeMake(headFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        damageRateFontLb:setAnchorPoint(ccp(0,0.5))
        damageRateFontLb:setPosition(ccp(0,damageRateItem:getContentSize().height/2))
        damageRateItem:addChild(damageRateFontLb,1)
        -- 损兵率
        local damageRateLb = GetTTFLabel(losePercent,G_t11)
        damageRateLb:setAnchorPoint(ccp(0,0.5))
        damageRateLb:setPosition(ccp(damageRateFontLb:getContentSize().width,damageRateItem:getContentSize().height/2))
        if losePercent~=0 then
            damageRateLb:setColor(G_ColorRed)
        end
        damageRateItem:addChild(damageRateLb,1)

        --判断是否有需要修理的坦克
        local repairTanks=tankVoApi:getRepairTanks()
        local isShowRepair=false
        if repairTanks~=nil then
            local RepairNum=SizeOfTable(repairTanks)
            if RepairNum>0 and newGuidMgr:isNewGuiding()==false then
                isShowRepair=true
            end
        end
        if initialData and initialData.battleType == G_FIGHT_TYPE_blueCave then
            isShowRepair = false
        end
        -- 需要修理
        if isShowRepair==true and  battleType and battleType ~= 13 then
            -- 点击跳转修理舰队
            local damageRepairLb = GetTTFLabelWrap(" ("..getlocal("new_result_damage_repair")..")",G_t11,CCSizeMake(infoCellWidth-headFontWidth-damageRateLb:getContentSize().width-gotoSp2:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            damageRepairLb:setAnchorPoint(ccp(0,0.5))
            damageRepairLb:setPosition(ccp(damageRateLb:getPositionX()+damageRateLb:getContentSize().width,damageRateItem:getContentSize().height/2))
            damageRateItem:addChild(damageRepairLb,1)
            -- 禁用按钮
            damageRateItem:setEnabled(true)
        end

        -- 分割线
        local lineSp = CCSprite:createWithSpriteFrameName("new_result_line.png")
        lineSp:setScaleX((infoCellWidth+25)/lineSp:getContentSize().width)
        lineSp:setScaleY(3/lineSp:getContentSize().height)
        lineSp:setPosition(ccp(infoCellWidth/2,0))
        damageRateItem:addChild(lineSp,1)

        -- y坐标变小
        infoPosY = infoPosY - infoCellHeight

        -- 是否有名次变化（军事演习）
        if initialData and initialData.shamRankChange~=nil then
            -- 名次变化背景
            local rankChangeBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,10,10),function()end)
            rankChangeBgSp:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
            rankChangeBgSp:setOpacity(0)
            rankChangeBgSp:setPosition(ccp(self.bgSize.width/2,infoPosY))
            infoBgSp:addChild(rankChangeBgSp,1)
            -- 名次变化文字
            local rankChangeFontLb = GetTTFLabelWrap(getlocal("new_result_rank_change"),G_t5,CCSizeMake(headFontWidth+25,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rankChangeFontLb:setAnchorPoint(ccp(0,0.5))
            rankChangeFontLb:setPosition(ccp(0,rankChangeBgSp:getContentSize().height/2))
            rankChangeBgSp:addChild(rankChangeFontLb,1)
            -- 名次变化数值
            local rankChangeStr = initialData.shamRankChange
            -- 名次变色
            local rankChangeColor = G_ColorWhite
            -- 名次上升
            if rankChangeStr>0 then
                rankChangeStr = rankChangeStr.."↑"
                rankChangeColor = G_ColorEquipGreen
            elseif rankChangeStr<0 then -- 名次下降
                rankChangeStr = rankChangeStr.."↓"
                rankChangeColor = G_ColorRed
            end
            local rankChangeLb = GetTTFLabelWrap(rankChangeStr,G_t5,CCSizeMake(headFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rankChangeLb:setAnchorPoint(ccp(0,0.5))
            rankChangeLb:setPosition(ccp(rankChangeFontLb:getContentSize().width,rankChangeBgSp:getContentSize().height/2))
            rankChangeLb:setColor(rankChangeColor)
            rankChangeBgSp:addChild(rankChangeLb,1)
            -- 分割线
            local lineSp = CCSprite:createWithSpriteFrameName("new_result_line.png")
            lineSp:setScaleX((infoCellWidth+25)/lineSp:getContentSize().width)
            lineSp:setScaleY(3/lineSp:getContentSize().height)
            lineSp:setPosition(ccp(infoCellWidth/2,0))
            rankChangeBgSp:addChild(lineSp,1)

            infoPosY = infoPosY - infoCellHeight
        end

        -- 总伤害值背景
        local totalHurtBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,10,10),function()end)
        totalHurtBgSp:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        totalHurtBgSp:setOpacity(0)
        totalHurtBgSp:setPosition(ccp(self.bgSize.width/2,infoPosY))
        infoBgSp:addChild(totalHurtBgSp,1)
        -- 总伤害文字
        local totalHurtFontLb = GetTTFLabelWrap(getlocal("new_result_total_hurt"),G_t5,CCSizeMake(headFontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        totalHurtFontLb:setAnchorPoint(ccp(0,0.5))
        totalHurtFontLb:setPosition(ccp(0,totalHurtBgSp:getContentSize().height/2))
        totalHurtBgSp:addChild(totalHurtFontLb,1)

        local hurtNumxx=FormatNumber(totalHurtNum)
        if demage then
            demage=math.min(100, demage*100)
            hurtNumxx=tostring(hurtNumxx).." (-"..demage.."%)"
        end

        -- 总伤害值
        local totalHurtLb = GetTTFLabel(hurtNumxx,G_t23)
        totalHurtLb:setAnchorPoint(ccp(0,0.5))
        totalHurtLb:setPosition(ccp(totalHurtFontLb:getContentSize().width,totalHurtBgSp:getContentSize().height/2))
        -- totalHurtLb:setColor(G_ColorYellow2)
        totalHurtBgSp:addChild(totalHurtLb,2)

        -- 伤害值背景光
        local hurtLightBg = CCSprite:createWithSpriteFrameName("new_result_hurt_light.png")
        hurtLightBg:setPosition(ccp(totalHurtLb:getPositionX()+totalHurtLb:getContentSize().width/2+5,totalHurtLb:getPositionY()))
        hurtLightBg:setScale((totalHurtLb:getContentSize().width+70)/hurtLightBg:getContentSize().width)
        totalHurtBgSp:addChild(hurtLightBg,1)
    end

    -- 战斗胜负的标志精灵
    local battleFlagSp = nil
    -- 显示奖励信息
    local function showRewardInfoHandler()

        local rewardBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width,awardHeight))
        rewardBgSp:setPosition(ccp(self.bgSize.width/2,btnBgHeight+rewardBgSp:getContentSize().height/2))
        rewardBgSp:setOpacity(0)
        self.bgLayer:addChild(rewardBgSp,1)

        local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
        lineSp:setScaleX((self.bgSize.width-50)/lineSp:getContentSize().width)
        lineSp:setScaleY(20/lineSp:getContentSize().height)
        lineSp:setPosition(ccp(self.bgSize.width/2,rewardBgSp:getContentSize().height))
        rewardBgSp:addChild(lineSp,3)

        local titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(99,16,2,2),function()end)
        titleBgSp:setContentSize(CCSizeMake(self.bgSize.width-100,topSpaceHeight-25))
        titleBgSp:setPosition(ccp(self.bgSize.width/2,rewardBgSp:getContentSize().height-titleBgSp:getContentSize().height/2))
        rewardBgSp:addChild(titleBgSp,1)

        local titleStr = getlocal("huode")..getlocal("award")
        if showGoStrong==true then
            titleStr = getlocal("new_result_go_strong")
        end
        local titleSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            titleSize = 22
        end
        local titleLb = GetTTFLabelWrap(titleStr,G_t4,CCSizeMake(titleBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setPosition(getCenterPoint(titleBgSp))
        -- titleLb:setColor(G_ColorYellowPro)
        titleBgSp:addChild(titleLb,1)

        if battleType==G_FIGHT_TYPE_LLDJ and isVictory==true then
              rewardBgSp:setVisible(false)
        end

        -- icon计算数量
        local aCount = 0
        -- 取坐标集合
        local posXTb = G_getIconSequencePosx(2,iconSize+35,self.bgSize.width/2,btnMaxNum)
        local posX = 0
        local posY = 0
        local icon = nil
        local delayTime = 0 -- 动画延迟

        local showIconNum = SizeOfTable(showDataTb)
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return math.ceil(showIconNum/btnMaxNum)
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(rewardBgSp:getContentSize().width,155)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for showIdx=1,btnMaxNum do

                    local v = showDataTb[idx*btnMaxNum+showIdx]
                    if v  then
                        icon = nil
                        aCount = aCount + 1
                        posX = posXTb[showIdx]

                        -- awardHeight：奖励信息总高度  
                        -- -topSpaceHeight:减去顶端空格
                        -- -math.ceil(k/4)*(iconSize/2)：因为icon的锚点是中间，所以减去icon一半的高度
                        -- -(math.ceil(k/4)-1)*centerSpaceHeight：减去中间的空格，为文字预留的
                        posY = 110 --awardHeight-topSpaceHeight-math.ceil(k/btnMaxNum)*(iconSize/2)-(math.ceil(k/btnMaxNum)-1)*centerSpaceHeight-(math.ceil(k/btnMaxNum)-1)*(iconSize/2+10)
                        -- 显示变强的图标
                        local addIconBg = nil

                        if v.type and v.type=="e" then
                            if v.eType then
                                if v.eType=="a" then
                                    icon = accessoryVoApi:getAccessoryIcon(v.key,nil,iconSize)
                                elseif v.eType=="f" then
                                    icon = accessoryVoApi:getFragmentIcon(v.key,nil,iconSize)
                                elseif v.pic and v.pic~="" then
                                    icon = CCSprite:createWithSpriteFrameName(v.pic)
                                end
                            end
                        elseif v.type and (v.type=="p" or v.type=="f" or v.type=="m" or v.type=="n" or v.type=="badge" or v.type=="tzjw" or v.type=="am" or v.type=="xsnd" or v.type=="zlcb" or  v.type=="dinner"or v.type=="allianceDinner" or v.type=="mecha" or v.type == "qcbs" or v.type=="drt") then
                                icon = G_getItemIcon(v,iconSize) 
                        elseif v.pic and v.pic~="" then
                            if v.type and v.type == "egg" then--这里需要彩蛋的图片
                              if G_isArab() == true then
                                  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
                              else
                                  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
                              end
                            elseif v.type and v.type == "zongzizuozhan" then--这里需要端午节材料的图片
                              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acDragonBFImages.plist")
                            end
                            -- 增加战力引导的图标
                            if v.bar and showGoStrong==true then
                                icon = LuaCCSprite:createWithSpriteFrameName(v.pic,operateHandler)
                                icon:setTouchPriority(-(layerNum-1)*20-4)
                                icon:setTag(100+v.class) -- 躲避前几位，idx+100
                                addIconBg = "iconBg_blue.png"
                            else
                                icon = CCSprite:createWithSpriteFrameName(v.pic)
                                
                            end
                        end
                        -- 海兵经验需要特殊处理
                        if v.type=="am" and v.key=="exp" then
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                        end
                        if v.type=="aw" or v.type=="alienArms" or v.type=="peakarena" or v.type=="qshy" then
                            addIconBg = "iconBg_blue.png"
                        end
                        local iconBg
                        local iconBgScale = 1
                        -- 判断图标是否需要背景
                        if addIconBg~=nil then
                            iconBg = CCSprite:createWithSpriteFrameName(addIconBg)
                            iconBgScale = iconSize/iconBg:getContentSize().width
                            iconBg:setScale(iconBgScale)
                            iconBg:setPosition(ccp(posX,posY))
                            cell:addChild(iconBg,1)
                        end
                        local iconScale = 1
                        if icon then
                            icon:setAnchorPoint(ccp(0.5,0.5))
                            icon:setPosition(ccp(posX,posY))
                            cell:addChild(icon,2)
                            iconScale=iconSize/icon:getContentSize().width
                            local scale2=iconSize/icon:getContentSize().height
                            if iconScale>scale2 then
                               iconScale=scale2
                            end
                            if v.pic == "player_exp.png" then
                                icon:setScale(0.8*0.95)
                            else
                                icon:setScale(iconScale)
                            end
                        end
                        ---------------处理首杀奖励------------------
                        if ptb and ptb.fw == 1 and ptb.lv and checkPointCfg and checkPointCfg[ptb.lv] and checkPointCfg[ptb.lv].firstKExp and showIdx == 1 and idx == 0 then
                        -- if showIdx == 1 then
                            local tempsp = G_addSp(cell, ccp(posX-30,posY+20), "common_firstKill.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
                            G_addWrapLb(tempsp, getCenterPoint(tempsp), getlocal("alienMonster_firstKill"), G_getLS(20,16), G_getW(tempsp), {anchorCcp=ccp(0.5,0.5),lbType="center"})
                        end
                        ---------------处理首杀奖励------------------
                        -- 数量
                        if v.num and tonumber(v.num)>0 then
                            local numLable = GetTTFLabelWrap("x"..FormatNumber(v.num),G_t11,CCSize(iconSize,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)--,"Helvetica-bold")
                            numLable:setAnchorPoint(ccp(1,0))
                            numLable:setPosition(ccp(posX+iconSize/2-5,posY-iconSize/2+5))
                            cell:addChild(numLable,3)
                        end
                        -- 坐标下移
                        posY = posY - iconSize/2 + 2

                        local timerSprite
                        local timerSpriteBg
                        -- 进度条
                        if v.bar then
                            local timerBarSp = CCSprite:createWithSpriteFrameName("new_result_bar.png")
                            if timerBarSp then
                                timerSprite = CCProgressTimer:create(timerBarSp)
                                timerSprite:setMidpoint(ccp(0,1))
                                timerSprite:setBarChangeRate(ccp(1, 0))
                                timerSprite:setType(kCCProgressTimerTypeBar)
                                timerSprite:setPosition(ccp(posX,posY-11))
                                timerSprite:setScale(1.1)
                                timerSprite:setPercentage(v.bar)
                                cell:addChild(timerSprite,3)

                                timerSpriteBg=CCSprite:createWithSpriteFrameName("new_result_bar_bg.png")
                                timerSpriteBg:setPosition(ccp(posX,posY-11))
                                timerSpriteBg:setScale(1.1)
                                cell:addChild(timerSpriteBg,2)
                            end
                            posY = posY - timerBarSp:getContentSize().height
                        end
                        -- 名字
                        local nameLable
                        local nameScale = 1
                        if v.name then
                            local nls = 22
                            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
                                nls = 16
                            end
                            nameLable = GetTTFLabelWrap(v.name,nls,CCSize(iconSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                            nameLable:setAnchorPoint(ccp(0.5,1))
                            nameLable:setPosition(ccp(posX,posY-8))
                            cell:addChild(nameLable,3)
                        end
                        local needScaleTb={} -- 需要添加缩放动画的node
                        local needFadeTb={} --需要添加渐显动画的node
                        if showGoStrong==true then
                            if icon then
                                table.insert(needScaleTb,{icon,iconScale})
                            end
                            if iconBg then
                                table.insert(needScaleTb,{iconBg,iconBgScale})
                            end
                            if timerSprite then
                                table.insert(needFadeTb,timerSprite)
                            end
                            if timerSpriteBg then
                                table.insert(needFadeTb,timerSpriteBg)
                            end
                            if nameLable then
                                table.insert(needFadeTb,nameLable)
                            end
                            -- 先缩小
                            for idx,vo in pairs(needScaleTb) do
                                if vo[1] then
                                    vo[1]:setScale(0.001)
                                end
                            end
                            -- 先隐藏
                            for idx,vo in pairs(needFadeTb) do
                                vo:setVisible(false)
                            end
                            local acDelay
                            local acScale1
                            local acScale2
                            local acCallFunc
                            local acSeq
                            local acArr
                            local acTime = 0.4+0.2 -- 缩放动画的时间
                            local function showNameFunc()
                                for idx,vo in pairs(needFadeTb) do
                                    vo:setVisible(true)
                                end
                            end
                            for idx,vo in pairs(needScaleTb) do
                                if vo[1] and vo[2] then
                                    acDelay = CCDelayTime:create(delayTime)
                                    acScale1 = CCScaleTo:create(0.2,vo[2]+0.15)
                                    acScale2 = CCScaleTo:create(0.1,vo[2])
                                    acCallFunc = CCCallFunc:create(showNameFunc)
                                    acArr = CCArray:create()
                                    acArr:addObject(acDelay)
                                    acArr:addObject(acScale1)
                                    acArr:addObject(acScale2)
                                    acArr:addObject(acCallFunc)
                                    acSeq = CCSequence:create(acArr)
                                    vo[1]:runAction(acSeq)
                                end
                            end
                            delayTime = delayTime + 0.25
                        end
                    end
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
        local hd=LuaEventHandler:createHandler(tvCallBack)
        showDataTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(rewardBgSp:getContentSize().width,rewardBgSp:getContentSize().height-titleBgSp:getContentSize().height-10),nil)
        showDataTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
        showDataTv:setPosition(ccp(0,0))
        rewardBgSp:addChild(showDataTv,2)
        showDataTv:setMaxDisToBottomOrTop(120)

        local logoPicName = "battle_result_sign_lose.png"
        local logoPosY = self.bgSize.height+10
        if isVictory==true and showGoStrong~=true then
            logoPicName = "battle_result_sign_victory.png"
            if resultStar and resultStar>0 then
                logoPosY = self.bgSize.height+65
            end
        end
        battleFlagSp = CCSprite:createWithSpriteFrameName(logoPicName)
        if battleFlagSp then
            battleFlagSp:setPosition(ccp(self.bgSize.width/2,logoPosY+battleFlagSp:getContentSize().height/2))
            self.bgLayer:addChild(battleFlagSp,2)
        end

        if battleType==G_FIGHT_TYPE_LLDJ then
              local tscore=initialData.tscore or 0
              local score=initialData.score or 0
              local urank=initialData.urank or 0
              local uk=initialData.uk or 0
              local rank=uk
              local color_score=nil
              local color_rank=nil

              local pic=nil

              if rank>0 then
                  pic="lldj_arrow_up.png"
                  color_rank=G_ColorEquipGreen
              elseif rank<0 then
                  pic="lldj_arrow_down.png"
                  color_rank=G_ColorRed
              end

              if score>0 then
                 score="+"..tostring(score)
                 color_score=G_ColorEquipGreen
               elseif score<0 then
                  score=tostring(score)
                  color_score=G_ColorRed
               else
                score=nil
               end

                local lldj_sy=self.bgSize.height-(isVictory==true and 135 or 80)
              local slb=G_addLb(self.bgLayer, ccp(size.width*0.5-10,lldj_sy), getlocal("lldj_fight_result_desc_rank",{urank==0 and getlocal("dimensionalWar_out_of_rank") or urank})..(pic and "(" or ""), 22, {anchorCcp=ccp(0.5,0.5), fColor=color_rank})
              if pic then
                  local ssp=G_addSp(self.bgLayer, ccp(G_getPx(slb)+G_getW(slb)*0.5, G_getPy(slb)), pic, {anchorCcp=ccp(0,0.5)})
                  G_addLb(self.bgLayer, ccp(G_getPx(ssp)+G_getW(ssp), G_getPy(slb)), (urank==0 and "" or math.abs(rank))..")", 22, {anchorCcp=ccp(0,0.5), fColor=color_rank})
              end

              local scoreStr=score and "("..score..")" or ""
              G_addLb(self.bgLayer, ccp(size.width*0.5,G_getPy(slb)-35), getlocal("lldj_fight_result_desc_score",{tscore})..scoreStr, 22, {anchorCcp=ccp(0.5,0.5), fColor=color_score})
         end
    end

    local function showBottomBtnFunc()

        local funcBtnTb = {}

        -- 关闭
        local function closeHandler()
            PlayEffect(audioCfg.mouseClick)
            self.bgLayer:setVisible(false)
            local flag=checkPointVoApi:getRefreshFlag()
            if flag==0 and G_WeakTb.checkPoint then
                G_WeakTb.checkPoint:refresh()
            end
            commondCloseFunc(true)
            if initialData and initialData.greatRouteShowReward then
                initialData.greatRouteShowReward(isVictory)
            end
        end
        local closeVo = {}
        closeVo.type = "close"
        closeVo.showIdx = 4
        closeVo.picNormal = "BtnOkSmall.png"
        closeVo.picDown = "BtnOkSmall_Down.png"
        closeVo.showStr = getlocal("fight_close")
        closeVo.handler = closeHandler
        table.insert(funcBtnTb,closeVo)

        -- 新手引导不可以重播
        if newGuidMgr and newGuidMgr:isNewGuiding()==true then
        -- 触发引导不可以重播
        elseif otherGuideMgr and otherGuideMgr.isGuiding==true then
        -- 军团boss不支持回放
    		elseif initialData and initialData.isAllianceBoss==true then
        elseif initialData and initialData.battleType and initialData.battleType==G_FIGHT_TYPE_4TH then
        else
            -- 回放录像
            local function replayBattleHandler()
                battleScene:close()
                -- 重新播放
                if initialData then
                    initialData.isReplay = true
                    battleScene:initData(initialData)
                end
            end
            local replayVo = {}
            replayVo.type = "replay"
            replayVo.showIdx = 1
            replayVo.picNormal = "BtnOkSmall.png"
            replayVo.picDown = "BtnOkSmall_Down.png"
            replayVo.showStr = getlocal("new_result_replay")
            replayVo.handler = replayBattleHandler
            table.insert(funcBtnTb,replayVo)
        end

        -- facebook分享按钮
        if isShowFeed==true then
            local function sendFeedHandler()
                local function sendFeedCallback()
                    local function feedsawardHandler(fn,data)
                        if base:checkServerData(data)==true then
                            if G_curPlatName()=="12" or G_curPlatName()=="androidzhongshouyouru" or G_curPlatName()=="0" then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
                            end
                            closeHandler()
                        end
                    end
                    socketHelper:feedsaward(1,feedsawardHandler)
                end
                G_sendFeed(1,sendFeedCallback)
            end
            local feedVo = {}
            feedVo.type = "feed"
            feedVo.showIdx = 3
            feedVo.picNormal = "BtnOkSmall.png"
            feedVo.picDown = "BtnOkSmall_Down.png"
            feedVo.showStr = getlocal("feedBtn")
            feedVo.handler = sendFeedHandler
            table.insert(funcBtnTb,feedVo)
        end

        -- 异星武器 掠夺 再战一次
        if isVictory==false and battleType==8 then
            local function againHandler()
                if alienWeaponTradeVoApi:getLastRobUserId()~=nil then
                    local gemsCost = alienWeaponTradeVoApi:getRobCostGems()
                    if gemsCost==-1 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_no_buy_num"),nil,layerNum)
                        closeHandler()
                        do return end
                    end
                    local function showSetTroopDialogFunc()
                        alienWeaponTradeVoApi:showSetTroopDialog(alienWeaponTradeVoApi:getLastRobUserId(),layerNum,gemsCost)
                    end
                    -- 需要花费钻石
                    if gemsCost>0 then
                        local function onConfirm()
                            -- 判断钻石是否足够
                            local needGem = gemsCost - playerVoApi:getGems()
                            if needGem>0 then
                                GemsNotEnoughDialog(nil,nil,needGem,layerNum+1,gemsCost)
                            else
                                showSetTroopDialogFunc()
                            end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_rob_not_free",{gemsCost,alienWeaponTradingCfg.addAttackNum}),nil,layerNum+1)
                    else
                        showSetTroopDialogFunc()
                    end
                end
                closeHandler()
            end
            local againVo = {}
            againVo.type = "again"
            againVo.showIdx = 2
            againVo.picNormal = "BtnOkSmall.png"
            againVo.picDown = "BtnOkSmall_Down.png"
            againVo.showStr = getlocal("alienWeapon_rob_again")
            againVo.handler = againHandler
            table.insert(funcBtnTb,againVo)
        elseif isVictory==false and battleType and battleType == 45 then
            local function againHandler()
                local state = championshipWarVoApi:getWarState()
                if state ~= 10 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_notin_personalwar"), 30)
                    closeHandler()
                    do return end
                end
                local cfg = championshipWarVoApi:getWarCfg()
                if championshipWarVoApi:getAttackNum() >= cfg.singleWarTimes then
                  smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("championshipWar_personal_resetMax"),nil,layerNum)
                  closeHandler()
                  do return end
                end
                local price = cfg.singleWarCost[championshipWarVoApi:getAttackNum() + 1] or 0
                -- print("cjl --------->>> 重置战斗")
                local function onSureLogic()
                    local ownGems = playerVoApi:getGems()
                    if ownGems < price then
                        local function buyGems()
                            vipVoApi:showRechargeDialog(layerNum + 1)
                        end
                        G_showSecondConfirm(layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {price,ownGems,price - ownGems}), false, buyGems)
                        closeHandler()
                        do return end
                    end
                    championshipWarVoApi:buyBuffOrTroops(2, function()
                        playerVoApi:setGems(playerVoApi:getGems() - price)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_success_str"), 30)
                        closeHandler()
                    end)
                end
                local function secondTipFunc(sbFlag)
                    local sValue = base.serverTime .. "_" .. sbFlag
                    G_changePopFlag("cswPersonalDialog_resetBattle", sValue)
                end
                if G_isPopBoard("cswPersonalDialog_resetBattle") then
                    G_showSecondConfirm(layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("championshipWar_second_tip_des", {price}), true, onSureLogic, secondTipFunc)
                else
                    onSureLogic()
                end
            end
            local againVo = {}
            againVo.type = "champion"
            againVo.showIdx = 2
            againVo.picNormal = "BtnOkSmall.png"
            againVo.picDown = "BtnOkSmall_Down.png"
            againVo.showStr = getlocal("championshipWar_personal_resetBattle")
            againVo.handler = againHandler
            table.insert(funcBtnTb,againVo)
        end

        -- 按钮排序 从小到大 
        local function sortAsc(a,b)
            return a.showIdx < b.showIdx
        end
        table.sort(funcBtnTb,sortAsc)

        local btnBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        btnBgSp:setContentSize(CCSizeMake(self.bgSize.width,btnBgHeight))
        btnBgSp:setPosition(ccp(self.bgSize.width/2,btnBgSp:getContentSize().height/2))
        btnBgSp:setOpacity(0)
        self.bgLayer:addChild(btnBgSp,1)

        -- 按钮总数量
        local btnNum = SizeOfTable(funcBtnTb)
        local btnPosX = G_getIconSequencePosx(2,self.bgSize.width/btnNum,self.bgSize.width/2,btnNum)
        local btnMenu = CCMenu:create()
        local btnItem
        local btnFontSize = 26
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            btnFontSize = 23
        end
        for k,v in pairs(funcBtnTb) do
            btnItem = GetButtonItem(v.picNormal,v.picDown,v.picDown,v.handler,nil,v.showStr,G_t8)
            if v.type == "champion" then
                btnItem:setAnchorPoint(ccp(0.5,0.5))
                local resetBtn = CCMenu:createWithItem(btnItem)
                resetBtn:setAnchorPoint(ccp(0.5,0.5))
                resetBtn:setPosition(ccp(self.bgSize.width/2,self.bgSize.height/2-40))
                resetBtn:setTouchPriority(-(layerNum-1)*20-5)
                self.bgLayer:addChild(resetBtn)

                local cfg = championshipWarVoApi:getWarCfg()
                local price = cfg.singleWarCost[championshipWarVoApi:getAttackNum() + 1] or 0
                if championshipWarVoApi:getAttackNum() == cfg.singleWarTimes then
                    btnItem:setEnabled(false)
                end
                local goldLb = GetTTFLabel(tostring(price), 20)
                goldLb:setAnchorPoint(ccp(1, 0.5))
                goldLb:setPosition(resetBtn:getPositionX(), resetBtn:getPositionY() + 60)
                self.bgLayer:addChild(goldLb)
                local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldSp:setAnchorPoint(ccp(0, 0.5))
                goldSp:setPosition(goldLb:getPosition())
                self.bgLayer:addChild(goldSp)
                local countLb = GetTTFLabel(getlocal("championshipWar_lottery_num", {championshipWarVoApi:getAttackNum() .. "/" .. cfg.singleWarTimes}), 22)
                countLb:setAnchorPoint(ccp(0.5, 1))
                countLb:setPosition(resetBtn:getPositionX(), resetBtn:getPositionY() - 40)
                self.bgLayer:addChild(countLb)
            else
              btnItem:setScale(1-btnNum*0.05)
              btnItem:setPosition(ccp(btnPosX[k],55))
              btnMenu:addChild(btnItem)
              if newGuidMgr and newGuidMgr:isNewGuiding()==true then
                btnItem:setPosition(ccp(btnPosX[k],G_getH(self.bgLayer)/2-183))
              end

              if v.type=="feed" and isShowFeed==true then
                  local feedFontSize = 20
                  if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
                      feedFontSize=18
                  end
                  local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),G_t5,CCSizeMake(feedFontSize*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                  feedDescLable:setAnchorPoint(ccp(0.5,0))
                  feedDescLable:setPosition(ccp(self.bgSize.width/2,btnItem:getPositionY()+btnItem:getContentSize().height/2*(1-btnNum*0.05)+5))
                  btnBgSp:addChild(feedDescLable,1)
              end
            end
        end
        btnMenu:setPosition(ccp(0,0))
        btnMenu:setTouchPriority(-(layerNum-1)*20-4)
        btnBgSp:addChild(btnMenu,1)
    end

    -- 显示战斗数据
    if battleType==G_FIGHT_TYPE_LLDJ then
    else
        showBattleDataInfoHandler()
    end
    -- 显示奖励信息
    showRewardInfoHandler()
    -- 显示底部按钮
    showBottomBtnFunc()

    if self.isUseAmi then
        self:show()
    end

    if isVictory==true then
        local bgUpLightSp = CCSprite:createWithSpriteFrameName("battle_result_bg_light.png")
        bgUpLightSp:setAnchorPoint(ccp(0.5,0.5))
        bgUpLightSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-30+170))
        bgUpLightSp:setScale(2.4)
        dialogBg:addChild(bgUpLightSp,-1)
        local acRotate = CCRotateBy:create(10,360)
        local repeatForever = CCRepeatForever:create(acRotate)
        bgUpLightSp:runAction(repeatForever)
    end

    if battleFlagSp~=nil then
        battleFlagSp:setScale(1)
    end
    --星星动画
    local function showStarAniFunc()
        if isVictory==true or (award and SizeOfTable(award)>0) then
            if resultStar and resultStar>0 and battleFlagSp~=nil then
                battleScene:showStarAni(battleFlagSp,resultStar)
            end
        end
    end

    local function showFlagAniFunc()
        local function playFlagMusicFunc()
            PlayEffect(audioCfg.battle_flag_down)
        end
        local flagScale = CCScaleTo:create(0.2,1)
        local flagFadeIn = CCFadeIn:create(0.1)
        local flagArr = CCArray:create()
        flagArr:addObject(flagFadeIn)
        flagArr:addObject(flagScale)
        local musicCallBack = CCCallFunc:create(playFlagMusicFunc)
        local flagSpwan = CCSpawn:create(flagArr)
        local delayTime = CCDelayTime:create(0.1)
        local showStarCallBack = CCCallFunc:create(showStarAniFunc)
        local acArr = CCArray:create()
        acArr:addObject(musicCallBack)
        acArr:addObject(delayTime)
        acArr:addObject(showStarCallBack)
        local seq = CCSequence:create(acArr)
        if battleFlagSp~=nil then
            battleFlagSp:runAction(seq)
        end
    end

    local function playBgMusicFunc()
        SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
        if isVictory==true then
            PlayEffect(audioCfg.battle_win)
        else
            PlayEffect(audioCfg.battle_lose)
        end
    end
    local bgMusicCall = CCCallFunc:create(playBgMusicFunc)
    local bgFadeIn = CCFadeTo:create(0.5,220)
    local showFlagCallBack = CCCallFunc:create(showFlagAniFunc)
    local bgAcArr = CCArray:create()
    bgAcArr:addObject(bgMusicCall)
    bgAcArr:addObject(bgFadeIn)
    bgAcArr:addObject(showFlagCallBack)
    local seq = CCSequence:create(bgAcArr)
    dialogBg:runAction(seq)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local waitLayer=CCSprite:create("scene/battle_result_background.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    waitLayer:setOpacity(0)
    waitLayer:setAnchorPoint(ccp(0.5,0.5))
    waitLayer:setPosition(ccp(0,0))
    waitLayer:setScaleY(G_VisibleSizeHeight/waitLayer:getContentSize().height)
    self.dialogLayer:addChild(waitLayer,-1)
    local bgFadeIn = CCFadeIn:create(0.5)
    waitLayer:runAction(bgFadeIn)

    -- 颜色遮罩
    local colorLayer = LuaCCScale9Sprite:createWithSpriteFrameName("battle_result_color.png",CCRect(25,25,1,1),function()end)
    colorLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    colorLayer:setAnchorPoint(ccp(0,0))
    colorLayer:setPosition(ccp(0,0))
    waitLayer:addChild(colorLayer,1)


    self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setPosition(ccp(self.bgLayer:getPositionX(),self.bgLayer:getPositionY()-100))
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight+200))
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,-1)
    return self.dialogLayer
end



function smallDialog:showMakePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum)
    local sd=smallDialog:new()
    local dialog=sd:initMakePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum)
    return sd
end
function smallDialog:initMakePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum)
    self.isTouch=nil
    self.isUseAmi=isuseami

    self.type="makePropsDialog"

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    if pid and propCfg[pid] then
        local id=tonumber(pid) or tonumber(RemoveFirstChar(pid))
        local itemData={p={}}
        itemData.p[pid]=1
        local itemTb=FormatItem(itemData,false)
        local item=itemTb[1]
        if maxNum and maxNum > 0 then
          self.maxNum=maxNum
        else
          self.maxNum = 0
        end
        
        
        if item then
            local sprite=bagVoApi:getItemIcon(pid)
            if sprite then
                sprite:setAnchorPoint(ccp(0.5,0.5))
                sprite:setPosition(75,size.height-160)
                dialogBg:addChild(sprite,2)
            end

            local nameLb=GetTTFLabelWrap(item.name,30,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(25,size.height-65))
            dialogBg:addChild(nameLb,1)
            nameLb:setColor(G_ColorGreen)
            
            local descLb=GetTTFLabelWrap(getlocal(item.desc),25,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(ccp(140,size.height-160))
            dialogBg:addChild(descLb,1)


            local height=200
            local numBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
            numBg:setPosition(ccp(size.width/2+20,height))
            numBg:setScaleY(100/numBg:getContentSize().height)
            numBg:setScaleX(size.width/numBg:getContentSize().width)
            dialogBg:addChild(numBg)

            self.useNum=1
            self.numLb=GetTTFLabel(getlocal("scheduleChapter",{self.useNum,self.maxNum}),40)
            self.numLb:setAnchorPoint(ccp(0.5,0.5))
            self.numLb:setPosition(ccp(size.width/2,height))
            dialogBg:addChild(self.numLb,1)


            local scale=1
            self.reduceSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp1:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp1:setPosition(ccp(150,height))
            self.reduceSp1:setScale(scale)
            dialogBg:addChild(self.reduceSp1,1)
            self.reduceSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp2:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp2:setPosition(ccp(150,height))
            self.reduceSp2:setScale(scale)
            dialogBg:addChild(self.reduceSp2,1)

            self.increaseSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp1:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp1:setPosition(ccp(size.width-150,height))
            self.increaseSp1:setRotation(180)
            self.increaseSp1:setScale(scale)
            dialogBg:addChild(self.increaseSp1,1)
            self.increaseSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp2:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp2:setPosition(ccp(size.width-150,height))
            self.increaseSp2:setRotation(180)
            self.increaseSp2:setScale(scale)
            dialogBg:addChild(self.increaseSp2,1)

            self.reduceSp1:setVisible(false)
            self.reduceSp2:setVisible(true)
            self.increaseSp1:setVisible(true)
            self.increaseSp2:setVisible(false)


            local function maxNumHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.useNum=self.maxNum
                self.numLb:setString(getlocal("scheduleChapter",{self.useNum,self.maxNum}))
                
                self.reduceSp1:setVisible(true)
                self.reduceSp2:setVisible(false)
                self.increaseSp1:setVisible(false)
                self.increaseSp2:setVisible(true)
            end
            local maxNumItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",maxNumHandler,2,getlocal("prop_use_max_num"),30)
            maxNumItem:setScale(0.6)
            local maxNumMenu=CCMenu:createWithItem(maxNumItem)
            maxNumMenu:setPosition(ccp(size.width-70,height))
            maxNumMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(maxNumMenu,1)


            local function useHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                -- print("self.useNum",self.useNum)
                if callback then
                    callback(self.useNum)
                end
                self:close()
            end
            local useBtnSize=25
            if G_getCurChoseLanguage()=="ru" then
                useBtnSize=22
            end
            local useItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",useHandler,2,getlocal("activity_dragonBF_make"),useBtnSize)
            -- useItem:setScale(0.8)
            local useMenu=CCMenu:createWithItem(useItem)
            useMenu:setPosition(ccp(size.width/2,80))
            useMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(useMenu,1)


            local function touchLayerHandler(eventType,x,y,touch)
                if eventType=="began" then
                    -- print("eventType",eventType,x,y,touch)
                    local reduceWidth,reduceHeight=self.reduceSp1:getContentSize().width*scale,self.reduceSp1:getContentSize().height*scale
                    local increaseWidth,increaseHeight=self.increaseSp1:getContentSize().width*scale,self.increaseSp1:getContentSize().height*scale
                    local reduceX,reduceY=self.reduceSp1:getPosition()
                    local increaseX,increaseY=self.increaseSp1:getPosition()
                    local rx=(G_VisibleSizeWidth-size.width)/2+reduceX
                    local ry=(G_VisibleSizeHeight-size.height)/2+reduceY
                    local ix=G_VisibleSizeWidth-rx
                    local iy=ry

                    if x>rx-reduceWidth/2 and x<rx+reduceWidth/2 and y>ry-reduceHeight/2 and y<ry+reduceHeight/2 then
                        self.isAdd=false
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    elseif x>ix-increaseWidth/2 and x<ix+increaseWidth/2 and y>iy-increaseHeight/2 and y<iy+increaseHeight/2 then
                        self.isAdd=true
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    end
                    return true
                elseif eventType=="moved" then
                    -- base:removeFromNeedRefresh(self)
                elseif eventType=="ended"  then
                    base:removeFromNeedRefresh(self)
                end
            end
            local touchLayer=CCLayer:create()
            self.dialogLayer:addChild(touchLayer,5)
            touchLayer:setTouchEnabled(true)
            touchLayer:registerScriptTouchHandler(touchLayerHandler,false,-(layerNum-1)*20-5,false)
            local rect=size
            touchLayer:setContentSize(rect)
            touchLayer:setPosition(getCenterPoint(self.dialogLayer))

        end
    end





    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end



function smallDialog:showAccessoryUpgradeDialog(bgSrc,size,fullRect,inRect,title,content,layerNum,callBackHandler)
      local sd=smallDialog:new()
      sd:initAccessoryUpgradeDialog(bgSrc,size,fullRect,inRect,title,content,layerNum,callBackHandler)
end


function smallDialog:initAccessoryUpgradeDialog(bgSrc,size,fullRect,inRect,title,content,layerNum,callBackHandler)
    self.isTouch=nil
    self.isUseAmi=true
    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    dialogBg:setOpacity(150)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    local titleLb=GetTTFLabelWrap(title,28,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-50))
    dialogBg:addChild(titleLb)
    
    local lbSize=22
    local cellWidth=size.width - 40
    local cellHeight=160
    local isMoved=false
    local isEnd = true

    self.message={}
    if SizeOfTable(content)>1 then
      isEnd = false
    elseif type(content)=="table" then
      self.message = content
    end
   
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.message)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local function onSelect(object,fn,tag)
            end

            local itemBg = LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),onSelect)
            itemBg:setAnchorPoint(ccp(0,0))
            itemBg:setContentSize(CCSizeMake(cellWidth-20,cellHeight-5))
            itemBg:setPosition(ccp(10,5))
            cell:addChild(itemBg)
            
            local index = idx + 1
            local itemData = self.message[index]
            local upgradeTimesLb = GetTTFLabel(getlocal("accessory_upgrade_recodeTimes",{index}),lbSize)
            upgradeTimesLb:setAnchorPoint(ccp(0,0.5))
            upgradeTimesLb:setPosition(20,cellHeight-25)
            cell:addChild(upgradeTimesLb)
            
            local resultLb
            if itemData.r == 1 then
              resultLb = GetTTFLabel(getlocal("accessory_upgrade_recodeResultSuc",{itemData.lv}),lbSize)
              resultLb:setColor(G_ColorYellowPro)
            else
              resultLb = GetTTFLabel(getlocal("fight_content_result_defeat"),lbSize)
              resultLb:setColor(G_ColorRed)
            end
            resultLb:setAnchorPoint(ccp(0,0.5))
            resultLb:setPosition(upgradeTimesLb:getPositionX()+upgradeTimesLb:getContentSize().width,upgradeTimesLb:getPositionY())
            cell:addChild(resultLb)

            local lineSp = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSp:setScale((cellWidth - 40)/lineSp:getContentSize().width)
            lineSp:setPosition(ccp(cellWidth/2,110))
            cell:addChild(lineSp)

            local costLb = GetTTFLabel(getlocal("willLostNums",{""}),lbSize)
            costLb:setAnchorPoint(ccp(0,0.5))
            costLb:setPosition(upgradeTimesLb:getPositionX(),80)
            cell:addChild(costLb)

            if itemData.cost then
              local iconSize = 40
              if itemData.cost.gold then
                  local costGoldIcon=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
                  costGoldIcon:setScale(iconSize/costGoldIcon:getContentSize().width)
                  costGoldIcon:setPosition(costLb:getPositionX() + costLb:getContentSize().width + 10 + iconSize/2,80)
                  cell:addChild(costGoldIcon)

                  local costGoldLb = GetTTFLabel(itemData.cost.gold,lbSize)
                  costGoldLb:setAnchorPoint(ccp(0,0.5))
                  costGoldLb:setPosition(costGoldIcon:getPositionX()+iconSize/2+10,costGoldIcon:getPositionY())
                  cell:addChild(costGoldLb)

                  if itemData.back and itemData.back.gold then
                    local backLb = GetTTFLabel(getlocal("accessory_upgrade_recodeBack",{itemData.back.gold}),lbSize)
                    backLb:setAnchorPoint(ccp(0,0.5))
                    backLb:setPosition(costGoldLb:getPositionX()+costGoldLb:getContentSize().width,costGoldIcon:getPositionY())
                    cell:addChild(backLb)
                  end
              end

              if itemData.cost.p6 then
                  local costP6Icon=CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg.p6.icon)
                  costP6Icon:setScale(iconSize/costP6Icon:getContentSize().width)
                  costP6Icon:setPosition(costLb:getPositionX() + costLb:getContentSize().width + 10 + iconSize/2,30)
                  cell:addChild(costP6Icon)

                  local costP6Lb = GetTTFLabel(itemData.cost.p6,lbSize)
                  costP6Lb:setAnchorPoint(ccp(0,0.5))
                  costP6Lb:setPosition(costP6Icon:getPositionX()+iconSize/2+10,costP6Icon:getPositionY())
                  cell:addChild(costP6Lb)
              end
            end


            -- GetTTFLabelWrap(v.str,v.size,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)

    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,460),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(20,105))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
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
        if isEnd==true then
            if callBackHandler~=nil then
              if type(callBackHandler) == "table" then
                callBackHandler[1]()
              else
                callBackHandler()
              end
            end
            self:close()
        elseif isEnd==false then
            if self and self.bgLayer and self.tv then
                self.bgLayer:stopAllActions()
                self.message=content
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                recordPoint.y=0
                self.tv:recoverToRecordPoint(recordPoint)
                tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
            end
            if callBackHandler~=nil and type(callBackHandler) == "table" then
              callBackHandler[2]()
            end
            isEnd=true
        end
    end
    self.sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),25,11)
    local sureMenu=CCMenu:createWithItem(self.sureBtn);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(sureMenu)
    if isEnd == false then
        tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("gemCompleted"))
    end
    
    local function touchLuaSpr()
        if self.isTouch==true and isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    if isEnd == false then
        local acArr=CCArray:create()
        for k,v in pairs(content) do
            local function showNextMsg()
                if self and self.tv and v then
                    table.insert(self.message,v)

                    self.tv:insertCellAtIndex(k-1)

                    if k==SizeOfTable(content) then
                        tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                        isEnd=true
                    end
                end
            end
            local callFunc1=CCCallFuncN:create(showNextMsg)
            local delay=CCDelayTime:create(0.5)

            acArr:addObject(delay)
            acArr:addObject(callFunc1)

        end
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end

end

--钻石红包详细信息面板
function smallDialog:showRedBagDetailDialog(layerNum,redGiftInfo)
      local sd=smallDialog:new()
      sd:initRedBagDetailDialog(layerNum,redGiftInfo)
end


function smallDialog:initRedBagDetailDialog(layerNum,redGiftInfo)
    self.isTouch=nil
    self.isUseAmi=true

    -- redGiftInfo = {
    --   channel=1,--频道类型  1世界  2 军团
    --   uid=123456,--红包发送者的UID
    --   vip=4,--红包发送者的vip
    --   pic=1,--红包发送者的头像
    --   picBox="b1",--红包发送者的头像框
    --   picAdd="a1",--红包发送者的头像挂饰
    --   name="my Test",--红包发送者的名字
    --   ts=base.serverTime + 7200,--红包过期时间
    --   id=1,--红包id
    --   pid="p3306",--红包对应道具id
    --   num=10,--红包总数
    --   list={{"111111",10,0},{"222222",20,0},{"333333",30,0},{"444444",40,0},{"555555",50,0}}--红包领取队列
    -- }

    
    local isMine = false --是不是我发的红包
    if redGiftInfo.uid == playerVoApi:getUid() then
      isMine = true
    end

    local recordList = redGiftInfo.list
    
    --我是否抢到了该红包
    local isGrabed = false
    if redGiftInfo.received == 1 then
       isGrabed = true
    elseif recordList then
      for k,v in pairs(recordList) do
        if v and v[1] == playerVoApi:getUid() then
          isGrabed = true
          break
        end
      end
    end


    

    local size = CCSizeMake(500,500)
    local function nilFunc()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("redBag_contentBg.png",CCRect(234, 193, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    local titleStr
    if isMine == false then 
      if isGrabed == true then
        titleStr = getlocal("redBag_getSuccess")
      elseif redGiftInfo.ts < base.serverTime then
        titleStr = getlocal("redBag_notExist")
      elseif redGiftInfo.num <= SizeOfTable(redGiftInfo.list) then
        titleStr = getlocal("activity_grabRed_grabOver")
      end
    else
      titleStr = getlocal("redBag_isMine")
    end
    local lbSize=28
    if G_isLongLanguage()==true then
        lbSize=18
    end
    if titleStr then
      local titleLb=GetTTFLabelWrap(titleStr,lbSize,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(ccp(size.width/2,size.height-28))
      dialogBg:addChild(titleLb)
      titleLb:setColor(ccc3(255, 221, 103))
    end
    
    local lbSize=22
    if G_isLongLanguage()==true then
        lbSize=16
    end
    local cellWidth=size.width - 40
    local cellHeight=size.height - 70


    -- local photoBg = CCSprite:createWithSpriteFrameName("redBag_photoBg.png")
    -- photoBg:setAnchorPoint(ccp(0,1))
    -- photoBg:setPosition(20,cellHeight)
    -- dialogBg:addChild(photoBg)
    
    local pic = redGiftInfo.pic
    local picBox
    if redGiftInfo.picBox or redGiftInfo.picAdd then
      picBox = {redGiftInfo.picBox,redGiftInfo.picAdd}
    end

    if isMine == true then
      pic = playerVoApi:getPic()
      picBox = playerVoApi:getPicOther()
    end

    local photoBg = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"redBag_photoBg.png",nil,redGiftInfo.uid)
    photoBg:setAnchorPoint(ccp(0,1))
    photoBg:setPosition(20,cellHeight)
    dialogBg:addChild(photoBg)

    -- local playerPic=playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
    -- playerPic:setAnchorPoint(ccp(0.5,0.5))
    -- local scale = math.min(photoBg:getContentSize().width/playerPic:getContentSize().width,photoBg:getContentSize().height/playerPic:getContentSize().height)
    -- playerPic:setScale(scale)
    -- playerPic:setPosition(ccp(photoBg:getContentSize().width * 0.5,playerPic:getContentSize().height * scale * 0.5))
    -- photoBg:addChild(playerPic,1)


    -- if picBox then
    --   local posTb = {ccp(photoBg:getContentSize().width/2,photoBg:getContentSize().height/2),ccp(0,photoBg:getContentSize().width)}
    --   playerVoApi:createPhotoOthers(picBox,posTb,photoBg:getContentSize().width,2,photoBg)     
    -- end

    
    cellHeight = cellHeight - photoBg:getContentSize().height - 10
    
    -- if redGiftInfo.vip and redGiftInfo.vip > 0 then
    --   local vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..redGiftInfo.vip..".png")
    --   vipIcon:setAnchorPoint(ccp(0.5,1))
    --   vipIcon:setPosition(photoBg:getPositionX()+photoBg:getContentSize().width/2, cellHeight)
    --   dialogBg:addChild(vipIcon)
    -- end


    local fromLb = GetTTFLabel(getlocal("redBag_from",{redGiftInfo.name,getlocal(propCfg[redGiftInfo.pid].name)}),lbSize)
    fromLb:setAnchorPoint(ccp(0,1))
    fromLb:setPosition(photoBg:getPositionX() + photoBg:getContentSize().width + 10,photoBg:getPositionY())
    dialogBg:addChild(fromLb)

    local overTsLb
    if redGiftInfo.ts > base.serverTime then
      overTsLb = GetTTFLabel(getlocal("redBag_overTime",{GetTimeStrWithMinUnit(redGiftInfo.ts - base.serverTime)}),lbSize)
    else
      overTsLb = GetTTFLabel(getlocal("redBag_notExist"),lbSize)
    end
    overTsLb:setAnchorPoint(ccp(0,1))
    overTsLb:setPosition(fromLb:getPositionX(),fromLb:getPositionY() - fromLb:getContentSize().height - 10)
    dialogBg:addChild(overTsLb)

    local getNum = 0
    if recordList and SizeOfTable(recordList) > 0 then
      getNum = SizeOfTable(recordList)
    end
    local lastNumLb = GetTTFLabel(getlocal("redBag_lastNum",{redGiftInfo.num - getNum}),lbSize)
    lastNumLb:setAnchorPoint(ccp(0,1))
    lastNumLb:setPosition(fromLb:getPositionX(),overTsLb:getPositionY() - overTsLb:getContentSize().height - 10)
    dialogBg:addChild(lastNumLb)


    cellHeight = cellHeight - 30
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("redBag_contentBox.png",CCRect(24, 24, 2, 2),nilFunc)
    contentBg:setContentSize(CCSizeMake(cellWidth,cellHeight - 20))
    contentBg:setPosition(size.width/2,20 + contentBg:getContentSize().height/2)
    dialogBg:addChild(contentBg)

    local contentStartY = contentBg:getContentSize().height-10
    local recordTitle = GetTTFLabel(getlocal("redBag_record"), 28)
    recordTitle:setAnchorPoint(ccp(0.5,1))
    recordTitle:setPosition(cellWidth/2,contentStartY)
    contentBg:addChild(recordTitle)

    contentStartY = contentStartY - recordTitle:getContentSize().height - 10

    local subTitleBg = CCSprite:createWithSpriteFrameName("redBag_titleBg.png")
    subTitleBg:setAnchorPoint(ccp(0.5,1))
    subTitleBg:setPosition(cellWidth/2,contentStartY)
    contentBg:addChild(subTitleBg)

    for i=1,3 do
      local subX,subStr
      if i == 1 then
        subX = 100
        subStr = getlocal("alliance_scene_button_info_name")
      elseif i == 2 then
        subX = subTitleBg:getContentSize().width/2
        subStr = getlocal("redBag_getMoney")
      elseif i == 3 then
        subX = subTitleBg:getContentSize().width - 100
        subStr = getlocal("alliance_event_time")
      end
      local subLb = GetTTFLabel(subStr,20)
      subLb:setAnchorPoint(ccp(0.5,0.5))
      subLb:setPosition(subX,subTitleBg:getContentSize().height/2)
      subTitleBg:addChild(subLb)
      subLb:setColor(ccc3(116, 174, 190))
    end

    contentStartY = contentStartY - subTitleBg:getContentSize().height - 10

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(recordList)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,40)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local recordItem = recordList[idx+1]

            local showName
            if recordItem[1] == playerVoApi:getUid() then
              showName = G_getShowNameForGm(recordItem[1],playerVoApi:getPlayerName())
            else
              showName = G_getShowNameForGm(recordItem[1],recordItem[2])
            end
            local nameLb = GetTTFLabel(showName,lbSize)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(90,20)
            cell:addChild(nameLb)
            nameLb:setColor(ccc3(197, 197, 197))


            local getNumLb = GetTTFLabel(recordItem[3],lbSize)
            getNumLb:setAnchorPoint(ccp(0.5,0.5))
            getNumLb:setPosition(cellWidth/2,20)
            cell:addChild(getNumLb)
            getNumLb:setColor(ccc3(197, 197, 197))


            local timeLb = GetTTFLabel(G_getDataTimeStr(recordItem[4]),lbSize)
            timeLb:setAnchorPoint(ccp(0.5,0.5))
            timeLb:setPosition(cellWidth - 90,20)
            cell:addChild(timeLb)
            timeLb:setColor(ccc3(197, 197, 197))

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)

    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,contentStartY-10),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local noOneGetLb = GetTTFLabelWrap(getlocal("redBag_noOneGet"),lbSize,CCSizeMake(cellWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noOneGetLb:setPosition(contentBg:getContentSize().width/2, 10 + (contentStartY-10)/2)
    contentBg:addChild(noOneGetLb)
    if recordList and SizeOfTable(recordList) > 0 then
      noOneGetLb:setVisible(false)
    end

    
    local function touchLuaSpr()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


function smallDialog:showAllRedBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
      local sd=smallDialog:new()
      local dialog=sd:initAllRedBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
      return sd
end


function smallDialog:initAllRedBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function nilFunc()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleLb=GetTTFLabel(getlocal("redBag_list"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

    local inRect=CCRect(168, 86, 10, 10)
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,nilFunc)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgSize.height-110))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setIsSallow(false)
    -- backSprie:setTouchPriority(-(layerNum-1)*20-1)
    backSprie:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-90))
    self.bgLayer:addChild(backSprie,1)

    local len = 0
    local chatTb = playerVoApi:getRedGiftTb(channel,true)
    if chatTb then
      len = SizeOfTable(chatTb)
    end
    if len > 0 then
      local isMoved=false
      local cellWidth=backSprie:getContentSize().width-10
      local bgH = 180  
      local function tvCallBack(handler,fn,idx,cel)
          if fn=="numberOfCellsInTableView" then
              return len
          elseif fn=="tableCellSizeForIndex" then
              return  CCSizeMake(cellWidth,bgH)
          elseif fn=="tableCellAtIndex" then
              local redGiftInfo=chatTb[idx+1]
              if redGiftInfo==nil then
                do return end
              end
              local bgW = 320

              local cell=CCTableViewCell:new()
              cell:autorelease()
                  
              local vip=0
              if redGiftInfo.vip then
                vip=redGiftInfo.vip or 0
              end

              local isUserSelf = false -- 是否是当前玩家发送的消息
              if redGiftInfo.uid == playerVoApi:getUid() then
                  isUserSelf = true
              end
              local typeSp
              local spSize = 70
              local typeWidth = 100
              local icon = "photo1.png"
              if redGiftInfo.pic ~= nil and redGiftInfo.pic ~= "" then
                local pic = redGiftInfo.pic
                if isUserSelf then
                  pic = playerVoApi:getPic()
                end
                typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
              end
              
              if typeSp == nil then
                typeSp = CCSprite:createWithSpriteFrameName(icon)
              end
              local typeScale=spSize/typeSp:getContentSize().width
              typeSp:setAnchorPoint(ccp(0.5,1))
              typeSp:setScale(typeScale)
              cell:addChild(typeSp,1)
              if isUserSelf then
                typeSp:setPosition(cellWidth-typeWidth/2,bgH)
              else
                typeSp:setPosition(typeWidth/2,bgH)
              end


              --vip
              -- local vipIcon=nil
              -- local vipIconY = bgH-typeSp:getContentSize().height*typeScale - 5
              -- if vip and vip~=0 and (G_curPlatName()=="0" and G_curPlatName()~="9007001" and G_curPlatName()~="9007002" and G_curPlatName()~="9007012" and G_curPlatName()~="9007006" and G_curPlatName()~="9007008" and G_curPlatName()~="9007010" and G_curPlatName()~="9007013" and G_curPlatName()~="9007015" and G_curPlatName()~="9007017" and G_curPlatName()~="9007019" and G_curPlatName()~="9007021" and G_curPlatName()~="9007023") then
              --   vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..vip..".png")
              --   vipIcon:setAnchorPoint(ccp(0.5,1))
              --   if isUserSelf then
              --     vipIcon:setPosition(cellWidth-typeWidth/2,vipIconY)
              --   else
              --     vipIcon:setPosition(typeWidth/2,vipIconY)
              --   end
              --   cell:addChild(vipIcon,5)
              -- end


              local senderLabel=GetTTFLabel(redGiftInfo.name,26)  
              if isUserSelf then
                senderLabel:setAnchorPoint(ccp(1,1))
                senderLabel:setPosition(ccp(cellWidth - typeWidth,bgH))
              else
                senderLabel:setAnchorPoint(ccp(0,1))
                senderLabel:setPosition(ccp(typeWidth,bgH))
              end
              cell:addChild(senderLabel,3)
              -- senderLabel:setColor(color)
                  
                  
              -- 时间
              local chatTs = tonumber(Split(redGiftInfo.id,"_")[1])
              local timeStr=G_chatTime(chatTs,true)
              timeLabel=GetTTFLabel(timeStr,18)
              timeLabel:setAnchorPoint(ccp(1,0.5))
              cell:addChild(timeLabel,4)
              timeLabel:setColor(ccc3(132, 181, 212))
              if isUserSelf then
                timeLabel:setPosition(ccp(cellWidth-typeWidth - bgW - 10,20))
              else
                timeLabel:setPosition(ccp(typeWidth + bgW  + timeLabel:getContentSize().width + 10,20))
              end

              
              local function msgBgClick(hd,fn,idx)
                local function showInfoFun(redGiftInfo)
                  smallDialog:showRedBagDetailDialog(layerNum+1,redGiftInfo)
                  if self:checkCanRefresh() == true then
                      if self.tv then
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                      end
                  end
                end
                playerVoApi:getRedInformation(redGiftInfo.id,showInfoFun)
              end
              local msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("redBag_chatMsgBg.png",CCRect(39, 46, 1, 1),msgBgClick)
              msgBg:setContentSize(CCSizeMake(bgW,bgH-60)) 
              msgBg:setTouchPriority(-(layerNum-1)*20-2)
              cell:addChild(msgBg,2)
              local icon = CCSprite:createWithSpriteFrameName("redBag_chatMsgIcon.png")
              icon:setAnchorPoint(ccp(0.5,0.5))
              icon:setPosition(bgW/2,msgBg:getContentSize().height-37)
              msgBg:addChild(icon)
             
               
              if isUserSelf then
                  msgBg:setAnchorPoint(ccp(1,0))
                  msgBg:setPosition(ccp(cellWidth - typeWidth+1,10))
              else
                  msgBg:setAnchorPoint(ccp(0,0))
                  msgBg:setPosition(ccp(typeWidth-1,10))
              end
              
              local tSize=22
              if G_isLongLanguage()==true then
                tSize=16
              end
              local openLb = GetTTFLabel(getlocal("redBag_open"),20)
              openLb:setAnchorPoint(ccp(0.5,0.5))
              openLb:setPosition(getCenterPoint(icon))
              icon:addChild(openLb)
              openLb:setColor(ccc3(199, 117, 44))

              local getLb = GetTTFLabel(getlocal("redBag_clickToGet"),tSize)
              getLb:setAnchorPoint(ccp(0.5,0.5))
              getLb:setPosition(bgW/2,30)
              msgBg:addChild(getLb)
              getLb:setColor(ccc3(229, 219, 158))

              if tonumber(redGiftInfo.uid) == playerVoApi:getUid() then
                    --该红包是我发出的
                    getLb:setString(getlocal("activity_chunjiepansheng_click_kan"))
              else
                if base.serverTime >= redGiftInfo.ts then
                  getLb:setString(getlocal("redBag_notExist"))
                else
                  local isGrabed = false
                  if redGiftInfo.received == 1 then
                     isGrabed = true
                  end
                  if isGrabed == true then
                    local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
                    rightIcon:setAnchorPoint(ccp(0.5,0.5))
                    rightIcon:setPosition(ccp(bgW + 50,msgBg:getContentSize().height/2))
                    msgBg:addChild(rightIcon)
                    getLb:setString(getlocal("redBag_getSuccess"))
                  elseif redGiftInfo.status==2 then
                    getLb:setString(getlocal("redBag_allGet"))
                  end
                end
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
      local hd=LuaEventHandler:createHandler(tvCallBack)
      self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,backSprie:getContentSize().height-10),nil)
      self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
      self.tv:setPosition(ccp(5,5))
      backSprie:addChild(self.tv,2)
      self.tv:setMaxDisToBottomOrTop(120)
    else
      local noTip = GetTTFLabel(getlocal("redBag_nolist"),28)
      noTip:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height/2)
      backSprie:addChild(noTip)
    end


    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end


--展开福袋详细信息面板方法
function smallDialog:showLuckyBagDetailDialog(layerNum,redGiftInfo)
    local sd = smallDialog:new()
    sd:initLuckyBagDetailDialog(layerNum,redGiftInfo)
end

--福袋详细面板打开
function smallDialog:initLuckyBagDetailDialog(layerNum,redGiftInfo)
    self.isTouch=nil
    self.isUseAmi=true

  
    local isMine = false --是不是我发的红包
    if redGiftInfo.uid == playerVoApi:getUid() then
        isMine = true
    end

    local recordList = redGiftInfo.list
    local vo = acZsfdVoApi:getAcVo()
    if vo == nil then
        return
    end
    local cfg = vo.acCfg

    local size = CCSizeMake(600,700)
    local function nilFunc()
  
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer = dialogBg
    self.bgSize = size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()


    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local titleStr = getlocal("activity_zsfd_rec_title")
    if vo and vo.version == 2 then 
        titleStr = getlocal("activity_zsfd_rec_title_v2")
    elseif vo and vo.version == 3 then 
        titleStr = getlocal("activity_zsfd_rec_title_v3")
    elseif vo and vo.version == 4 then 
        titleStr = getlocal("activity_zsfd_rec_title_v4")  
    end
    local lbSize=30
    if G_isLongLanguage()==true then
        lbSize=18
    end
    if titleStr then
        local titleLb=GetTTFLabelWrap(titleStr,lbSize,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(size.width/2,size.height-28))
        dialogBg:addChild(titleLb)
        titleLb:setColor(ccc3(101, 227, 254))
    end
  
    local lbSize=22
    if G_isLongLanguage()==true then
        lbSize=16
    end
    --剩余可领取次数
    local lasTimeLb = GetTTFLabel(getlocal("activity_zsfd_today",{(vo.limit),(cfg.playerLimit)}), 19)
    lasTimeLb:setAnchorPoint(ccp(0.5,0.5))
    lasTimeLb:setPosition(size.width / 2, size.height-70)
    dialogBg:addChild(lasTimeLb)

    local cellWidth = size.width
    local cellHeight=size.height - 90

  
    local pic = redGiftInfo.pic
    local picBox
    if redGiftInfo.picBox or redGiftInfo.picAdd then
        picBox = {redGiftInfo.picBox,redGiftInfo.picAdd}
    end


    if isMine == true then
        pic = playerVoApi:getPic()
        picBox = playerVoApi:getPicOther()
    end
    local photoBg = playerVoApi:getPlayerPhotoSpGroup(pic,picBox,"player_bgSmall.png",nil,redGiftInfo.uid)
    photoBg:setScale(2)
    photoBg:setAnchorPoint(ccp(0,1))
    photoBg:setPosition(20,cellHeight)
    dialogBg:addChild(photoBg)

  
    cellHeight = cellHeight - photoBg:getContentSize().height * 2 - 10
  

    local fromLb = GetTTFLabel(getlocal("activity_zsfd_from",{redGiftInfo.name}),lbSize)
    fromLb:setAnchorPoint(ccp(0,1))
    fromLb:setPosition(photoBg:getPositionX() + photoBg:getContentSize().width*2 + 30,photoBg:getPositionY() - 10)
    dialogBg:addChild(fromLb)
    if vo and vo.version == 2 then 
        fromLb:setString(getlocal("activity_zsfd_from_v2",{redGiftInfo.name}))
    elseif vo and vo.version == 3 then 
        fromLb:setString(getlocal("activity_zsfd_from_v3",{redGiftInfo.name}))
    elseif vo and vo.version == 4 then 
        fromLb:setString(getlocal("activity_zsfd_from_v4",{redGiftInfo.name}))
    end

    local  nothaveLb = GetTTFLabel(getlocal("activity_zsfd_yilingwan"),lbSize)
    nothaveLb:setAnchorPoint(ccp(0,1))
    nothaveLb:setColor(ccc3(249, 78, 65))
    nothaveLb:setPosition(photoBg:getPositionX() + photoBg:getContentSize().width*2 + 30,photoBg:getPositionY() - 80)
    dialogBg:addChild(nothaveLb)
    if vo and vo.version == 2 then
        nothaveLb:setString(getlocal("activity_zsfd_yilingwan_v2"))
    elseif vo and vo.version == 3 then
        nothaveLb:setString(getlocal("activity_zsfd_yilingwan_v3"))
    elseif vo and vo.version == 4 then
        nothaveLb:setString(getlocal("activity_zsfd_yilingwan_v4"))
    end
    if vo.limit <= 0 then 
        nothaveLb:setVisible(false)
    end

    if recordList then
        for k,v in pairs(recordList) do
            if v and v.uid == playerVoApi:getUid() then
                nothaveLb:setVisible(false)
                local getItemTb = FormatItem(v.reward, true, true)
                for k,v in pairs(getItemTb) do
                    G_addItem(dialogBg, layerNum, ccp(photoBg:getPositionX() + photoBg:getContentSize().width*2 + 60, photoBg:getPositionY() - 80), 60, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
                end
                break
            end
        end
    end

    local overTsLb
    if redGiftInfo.ts > base.serverTime then
        overTsLb = GetTTFLabel(getlocal("activity_zsfd_willend",{GetTimeStrWithMinUnit(redGiftInfo.ts - base.serverTime)}),lbSize)
        if vo and vo.version == 2 then 
            overTsLb:setString(getlocal("activity_zsfd_willend_v2",{GetTimeStrWithMinUnit(redGiftInfo.ts - base.serverTime)}))
        elseif vo and vo.version == 3 then 
            overTsLb:setString(getlocal("activity_zsfd_willend_v3",{GetTimeStrWithMinUnit(redGiftInfo.ts - base.serverTime)}))
        elseif vo and vo.version == 4 then 
            overTsLb:setString(getlocal("activity_zsfd_willend_v4",{GetTimeStrWithMinUnit(redGiftInfo.ts - base.serverTime)}))

        end
    else
        overTsLb = GetTTFLabel(getlocal("activity_zsfd_guoqi"),lbSize)
        if vo and vo.version == 2 then 
            overTsLb:setString(getlocal("activity_zsfd_guoqi_v2"))
        elseif vo and vo.version == 3 then 
            overTsLb:setString(getlocal("activity_zsfd_guoqi_v3"))
        elseif vo and vo.version == 4 then 
            overTsLb:setString(getlocal("activity_zsfd_guoqi_v4"))
        end
    end
    overTsLb:setAnchorPoint(ccp(0.5,0.5))
    overTsLb:setPosition(size.width / 2,  15)
    overTsLb:setColor(ccc3(249, 78, 65))
    dialogBg:addChild(overTsLb)

    local getNum = 0
    if recordList and SizeOfTable(recordList) > 0 then
        getNum = SizeOfTable(recordList)
    end

    cellHeight = cellHeight - 30
  
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(24, 24, 2, 2),nilFunc)
    contentBg:setContentSize(CCSizeMake(cellWidth-4,460))
    contentBg:setAnchorPoint(ccp(0.5, 1))
    contentBg:setPosition(size.width/2,cellHeight + 20)
   -- contentBg:setOpacity(0)
    dialogBg:addChild(contentBg)

    local contentStartY = contentBg:getContentSize().height-10

    local recordLbBg = G_addSp(contentBg, ccp(cellWidth/2,contentStartY - 15), "luckyBag_titleBg.png", {anchorCcp=ccp(0.5,0.5)})

    local recordTitle = GetTTFLabel(getlocal("activity_zsfd_yilingqu",{(SizeOfTable(recordList)),(cfg.bagLimit)}),19)
    recordTitle:setAnchorPoint(ccp(0.5,0.5))
    recordTitle:setPosition(recordLbBg:getContentSize().width/2, recordLbBg:getContentSize().height /2)
    recordTitle:setColor(ccc3(101, 227, 254))
    recordLbBg:addChild(recordTitle)


    contentStartY = contentStartY - recordTitle:getContentSize().height - 10

    --contentStartY = contentStartY - 10

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(recordList)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,85)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if idx%2 ~= 0 then
                local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("luckyBag_rewardBg.png",CCRect(2, 2, 2, 2),nilFunc)
                cellBg:setContentSize(CCSizeMake(cellWidth-4,80))
                cellBg:setAnchorPoint(ccp(0, 0))
                cellBg:setPosition(0,0)
                cell:addChild(cellBg) 
            end  

            local recordItem = recordList[idx+1]

            local photoBg = playerVoApi:getPlayerPhotoSpGroup(recordItem.pic, recordItem.picBox,"player_bgSmall.png",nil,recordItem.uid)
            photoBg:setAnchorPoint(ccp(0.5, 0.5))
            photoBg:setPosition(90,42)
            photoBg:setScale(1.2)
            cell:addChild(photoBg)

            local showName
            if recordItem.uid == playerVoApi:getUid() then
                showName = G_getShowNameForGm(recordItem.uid,playerVoApi:getPlayerName())
            else
                showName = G_getShowNameForGm(recordItem.uid,recordItem.nickname)
            end
            local nameLb = GetTTFLabel(showName,lbSize)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(130,42)
            cell:addChild(nameLb)
            nameLb:setColor(ccc3(197, 197, 197))

            local getItemTb = FormatItem(recordItem.reward, true, true)
            for k,v in pairs(getItemTb) do
                G_addItem(cell, layerNum, ccp(cellWidth - 150, 42), 60, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
            end

            -- local getNumLb = GetTTFLabel("1",lbSize)
            -- getNumLb:setAnchorPoint(ccp(0.5,0.5))
            -- getNumLb:setPosition(cellWidth - 100, 42)
            -- cell:addChild(getNumLb)
            -- getNumLb:setColor(ccc3(197, 197, 197))
            
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)

    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,contentStartY-10),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local noOneGetLb = GetTTFLabelWrap(getlocal("redBag_noOneGet"),lbSize,CCSizeMake(cellWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noOneGetLb:setPosition(contentBg:getContentSize().width/2, -cellHeight/2  + 40)
    contentBg:addChild(noOneGetLb)
    if recordList and SizeOfTable(recordList) > 0 then
        noOneGetLb:setVisible(false)
    end

  
    local function touchLuaSpr()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          PlayEffect(audioCfg.mouseClick)
          self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

--展开所有福袋信息方法
function smallDialog:showAllLuckyBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
    local sd=smallDialog:new()
    local dialog=sd:initAllLuckyBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
    return sd
end

--展开所有福袋面板打开
function smallDialog:initAllLuckyBagDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,channel)
    self.isTouch=false
    self.isUseAmi=isuseami

    local function touchHandler()
  
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
  
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function nilFunc()
    
    end
  
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
  
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
   
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
  
    local titleLb=GetTTFLabel(getlocal("activity_zsfd_list"),25)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb)
    local vo = acZsfdVoApi:getAcVo()
    if vo and vo.version == 2 then
        titleLb:setString(getlocal("activity_zsfd_list_v2"))
    elseif vo and vo.version == 3 then
        titleLb:setString(getlocal("activity_zsfd_list_v3"))
    elseif vo and vo.version == 4 then
        titleLb:setString(getlocal("activity_zsfd_list_v4"))
    end

    local inRect=CCRect(168, 86, 10, 10)
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,nilFunc)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgSize.height-80))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setIsSallow(false)
    backSprie:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-60))
    self.bgLayer:addChild(backSprie,1)

    local chatTb = nil 
    local len = 0
    local function listCallback(baglist)
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end
        chatTb = baglist
        if chatTb then
            len = SizeOfTable(chatTb)
        end
        local requestIdx = 1
        local function requestList()
            local function showInfoFun(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.zsfd.fudaiList then
                    if G_checkCanRrefreshAfterRequest(self) == false then
                        do return end
                    end
                    for k,v in pairs(sData.data.zsfd.fudaiList) do
                       table.insert(chatTb, v)
                    end 
                    if #sData.data.zsfd.fudaiList > 0 then
                        local recordY
                        if  #sData.data.zsfd.fudaiList == 10 then
                            recordY = -180 *10 - 60
                        else
                            recordY = -180* #sData.data.zsfd.fudaiList
                        end
                        len = SizeOfTable(chatTb)

                        local recordPoint = self.tv:getRecordPoint()
                        recordPoint.y = recordY 
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end 
                end
            end
            socketHelper:zsfd_openList(channel, requestIdx + 1, 10, showInfoFun)
            requestIdx = requestIdx + 1
        end
        if len > 0 then
            local isMoved=false
            local cellWidth=backSprie:getContentSize().width-10
            local bgH = 180  
            local function tvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    if len % 10 == 0 then 
                        return len + 1
                    else
                        return len
                    end
                elseif fn=="tableCellSizeForIndex" then
                    if idx == len then
                        return  CCSizeMake(cellWidth,60)
                    end

                    return  CCSizeMake(cellWidth,bgH)
                elseif fn=="tableCellAtIndex" then
                    if idx == #chatTb then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()

                        local function moreClick(hd,fn,idx)
                            if  self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                                if G_checkClickEnable() == false then
                                    do return end
                                else
                                    base.setWaitTime = G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                requestList()
                            end
                        end

                        local msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",CCRect(5, 5, 5, 5),moreClick)
                        msgBg:setContentSize(CCSizeMake(cellWidth, 100))
                        msgBg:setScaleY(0.5) 
                        msgBg:setTouchPriority(-(layerNum-1)*20-2)
                        msgBg:setPosition(ccp(cellWidth/2 , 0))
                        msgBg:setAnchorPoint(ccp(0.5, 0))
                        cell:addChild(msgBg,2)

                        local moreLabel = GetTTFLabel(getlocal("showMoreTen"),20)
    			        moreLabel:setPosition(ccp(cellWidth/2 , msgBg:getContentSize().height/2))
    			        msgBg:addChild(moreLabel,2)
                        moreLabel:setScaleY(2)
                        cell:setContentSize(CCSizeMake(cellWidth,40))
                        return cell
                    else
                        local redGiftInfo=chatTb[idx+1]
                        if redGiftInfo==nil then
                            do return end
                        end
                        local bgW = 320

                        local cell=CCTableViewCell:new()
                        cell:autorelease()
                            
                        local vip=0
                        if redGiftInfo.vip then
                            vip=redGiftInfo.vip or 0
                        end

                        local isUserSelf = false -- 是否是当前玩家发送的消息
                        if redGiftInfo.uid == playerVoApi:getUid() then
                            isUserSelf = true
                        end
                        local typeSp
                        local spSize = 70
                        local typeWidth = 100
                        local icon = "photo1.png"
                        if redGiftInfo.pic ~= nil and redGiftInfo.pic ~= "" then
                            local pic = redGiftInfo.pic
                            if isUserSelf then
                                pic = playerVoApi:getPic()
                            end
                            typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
                        end
                        
                        if typeSp == nil then
                            typeSp = CCSprite:createWithSpriteFrameName(icon)
                        end
                        local typeScale=spSize/typeSp:getContentSize().width
                        typeSp:setAnchorPoint(ccp(0.5,1))
                        typeSp:setScale(typeScale)
                        cell:addChild(typeSp,1)
                        if isUserSelf then
                            typeSp:setPosition(cellWidth-typeWidth/2,bgH)
                        else
                            typeSp:setPosition(typeWidth/2,bgH)
                        end

                        local senderLabel=GetTTFLabel(redGiftInfo.name,26)  
                        if isUserSelf then
                            senderLabel:setAnchorPoint(ccp(1,1))
                            senderLabel:setPosition(ccp(cellWidth - typeWidth,bgH))
                        else
                            senderLabel:setAnchorPoint(ccp(0,1))
                            senderLabel:setPosition(ccp(typeWidth,bgH))
                        end
                        cell:addChild(senderLabel,3)

                        -- 时间
                        local chatTs = tonumber(Split(redGiftInfo.ts,"_")[1])
                        local timeStr=G_chatTime(redGiftInfo.ts,true)
                        timeLabel=GetTTFLabel(timeStr,18)
                        timeLabel:setAnchorPoint(ccp(1,0.5))
                        cell:addChild(timeLabel,4)
                        timeLabel:setColor(ccc3(132, 181, 212))
                        if isUserSelf then
                            timeLabel:setPosition(ccp(cellWidth-typeWidth - bgW - 10,20))
                        else
                            timeLabel:setPosition(ccp(typeWidth + bgW  + timeLabel:getContentSize().width + 10,20))
                        end

                        local msgBg = nil

                        local function msgBgClick(hd,fn,idx)
                            if self and self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                                if G_checkClickEnable() == false then
                                    do return end
                                else
                                    base.setWaitTime = G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)

                                if base.serverTime >= redGiftInfo.ts then
                                    local  vo = acZsfdVoApi:getAcVo()
                                    if vo and vo.version == 2 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi_v2"),30)
                                    elseif vo and vo.version == 3 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi_v3"),30)
                                    elseif vo and vo.version == 4 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi_v4"),30)
                                    else
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_guoqi"),30)
                                    end
                                    do return end
                                end
                                if acZsfdVoApi == nil then 
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_jieshu"),30)
                                    do return end
                                end
                                local fudaiId = redGiftInfo.id
                                local function reciveCallback(fn, data)
                                    local ret, sData = base:checkServerData(data)
                                    if ret == true and sData.data.zsfd then
                                        acZsfdVoApi:updateData(sData.data.zsfd)
                                        if sData.data.zsfd.rewards then
                                            FormatItem2(sData.data.zsfd.rewards, true, true)
                                        end
                                        local bagStatus = acZsfdVoApi:getFudaiInformation(fudaiId)
                                        if bagStatus  == nil then 
                                            acZsfdVoApi:setFudaiInformation(fudaiId, 1)
                                            eventDispatcher:dispatchEvent("chatDialog.refreshFudai")
                                            local function callrefresh()
                                                if G_checkCanRrefreshAfterRequest(self) == false then
                                                    do return end
                                                end
                                                if self and self.tv then
                                                    local recordPoint=self.tv:getRecordPoint()
                                                    self.tv:reloadData()
                                                    self.tv:recoverToRecordPoint(recordPoint)
                                                end
                                                if sData.data.fudaiInfo then
                                                    smallDialog:showLuckyBagDetailDialog(layerNum+1,sData.data.fudaiInfo)
                                                end
                                            end

                                            if tolua.cast(msgBg, "CCSprite") == nil then
                                                return
                                            end
                                            local callFunc=CCCallFunc:create(callrefresh)
                                            local bagbg = G_addSp(msgBg, ccp(msgBg:getContentSize().width / 2 + 3, msgBg:getContentSize().height / 2 + 23), "ac_zsfd_open_bg.png", {anchorCcp=ccp(0.5,0.5), opacity=0})
                                            local bagtop = G_addSp(msgBg, ccp(msgBg:getContentSize().width / 2 +3, msgBg:getContentSize().height/ 2 - 40), "ac_zsfd_open_top.png", {anchorCcp=ccp(0.5,0), opacity=0})
                                            local spawn1 = G_getActionSpawn({CCFadeOut:create(0.2), CCMoveTo:create(0.1, ccp(msgBg:getContentSize().width / 2 +3, msgBg:getContentSize().height/ 2 - 80))})
                                            bagtop:runAction(G_getActionSequence({CCDelayTime:create(0.15), CCFadeIn:create(0.1), spawn1, CCDelayTime:create(0.15),callFunc}))
                                            bagbg:runAction(G_getActionSequence({CCDelayTime:create(0.15),CCFadeIn:create(0.1),CCDelayTime:create(0.2), CCFadeOut:create(0.1)}))
                                            G_addOneEff(msgBg, ccp(msgBg:getContentSize().width / 2, msgBg:getContentSize().height / 2 + 35), 15, "ac_zsfd_open_", {startIdx = 0,isOne = false,delay = 0.08, scale = 2.5, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                                        else
                                            acZsfdVoApi:setFudaiInformation(fudaiId, 1)
                                            if G_checkCanRrefreshAfterRequest(self) == true then
                                                if self and self.tv then
                                                    local recordPoint=self.tv:getRecordPoint()
                                                    self.tv:reloadData()
                                                    self.tv:recoverToRecordPoint(recordPoint)
                                                end

                                                if sData.data.fudaiInfo then
                                                    smallDialog:showLuckyBagDetailDialog(layerNum+1,sData.data.fudaiInfo)
                                                end
                                            end
                                        end
                                    end
                                end
                                local bagStatus = acZsfdVoApi:getFudaiInformation(fudaiId)
                                local cfg
                                if acZsfdVoApi then
                                    local vo = acZsfdVoApi:getAcVo()
                                    cfg = vo.acCfg
                                end
                                if cfg ~= nil then
                                    if playerVoApi:getPlayerLevel() >= cfg.levelLimit then
                                        socketHelper:zsfd_reciveLuckBag(channel, fudaiId, reciveCallback)
                                    else
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_dengji",{cfg.levelBag}),30)
                                        do return end
                                    end
                                else
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_zsfd_jieshu"),30)
                                end
                            end
                        end

                        local bagStatus = acZsfdVoApi:getFudaiInformation(redGiftInfo.id)
                        if bagStatus then
                            if bagStatus == 1 or bagStatus == 2 then 
                                msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("luxkyBg_chatMsgcivedBg.png",CCRect(1, 1, 1, 1),msgBgClick)
                            end
                        else
                            msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("luxkyBg_chatMsgBg.png",CCRect(1, 1, 1, 1),msgBgClick)
                            G_addOneEff(msgBg, ccp(msgBg:getContentSize().width / 2 +15, msgBg:getContentSize().height / 2), 14, "ac_zsfd_tixing_", {startIdx = 0,isOne = false,delay = 0.08, scale = 2.5, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        end
                        msgBg:setContentSize(CCSizeMake(bgW,bgH-60)) 
                        msgBg:setTouchPriority(-(layerNum-1)*20-2)
                        cell:addChild(msgBg,2)


                        if isUserSelf then
                            msgBg:setAnchorPoint(ccp(1,0))
                            msgBg:setPosition(ccp(cellWidth - typeWidth+1,10))
                        else
                            msgBg:setAnchorPoint(ccp(0,0))
                            msgBg:setPosition(ccp(typeWidth-1,10))
                        end
                        
                        local tSize=22
                        if G_isLongLanguage()==true then
                            tSize=16
                        end
                        local openLb = GetTTFLabel(getlocal("activity_zsfd_open"),24)
                        openLb:setAnchorPoint(ccp(0.5,0.5))
                        openLb:setPosition(bgW/2+10,80)
                        msgBg:addChild(openLb)

                        local getLb = GetTTFLabel(getlocal("activity_zsfd_clickrec"),tSize)
                        getLb:setAnchorPoint(ccp(0.5,0.5))
                        getLb:setPosition(bgW/2,30)
                        msgBg:addChild(getLb)
                        getLb:setColor(ccc3(229, 219, 158))
                        local vo = acZsfdVoApi:getAcVo()
                        if vo and vo.version == 2 then
                            getLb:setString(getlocal("activity_zsfd_clickrec_v2"))
                        elseif vo and vo.version == 3 then
                            getLb:setString(getlocal("activity_zsfd_clickrec_v3"))
                        elseif vo and vo.version == 4 then
                            getLb:setString(getlocal("activity_zsfd_clickrec_v4"))
                        end


                        local bagStatus = acZsfdVoApi:getFudaiInformation(redGiftInfo.id)
                        if bagStatus then
                            if bagStatus == 1 or bagStatus == 2 then
                                getLb:setString(getlocal("activity_zsfd_clicklook"))
                                openLb:setString(getlocal("activity_zsfd_look"))
                                local rightIcon=CCSprite:createWithSpriteFrameName("luckyBag_tipSimple.png")
                                    rightIcon:setAnchorPoint(ccp(0.5,0.5))
                                    rightIcon:setPosition(ccp(msgBg:getContentSize().width/2 +120, 110))
                                    msgBg:addChild(rightIcon)
                            end
                        elseif base.serverTime >= redGiftInfo.ts then
                            getLb:setString(getlocal("activity_zsfd_end"))
                            getLb:setColor(G_ColorWhite)
                            local vo = acZsfdVoApi:getAcVo()
                            if vo and vo.version == 2 then
                                getLb:setString(getlocal("activity_zsfd_end_v2"))
                            elseif vo and vo.version == 3 then
                                getLb:setString(getlocal("activity_zsfd_end_v3"))
                            elseif vo and vo.version == 4 then
                                getLb:setString(getlocal("activity_zsfd_end_v4"))
                            end
                        end
                        return cell
                    end
                elseif fn=="ccTouchBegan" then
                    isMoved=false
                    return true
                elseif fn=="ccTouchMoved" then
                    isMoved=true
                elseif fn=="ccTouchEnded"  then

                end
            end
            local hd=LuaEventHandler:createHandler(tvCallBack)
            self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,backSprie:getContentSize().height-10),nil)
            self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
            self.tv:setPosition(ccp(5,5))
            backSprie:addChild(self.tv,2)
            self.tv:setMaxDisToBottomOrTop(120)
        else
            local noTip = GetTTFLabel(getlocal("redBag_nolist"),28)
            noTip:setPosition(backSprie:getContentSize().width/2, backSprie:getContentSize().height/2)
            backSprie:addChild(noTip)
        end
    end    
    chatVoApi:getLuckBagList(channel,1,10,listCallback) 


    local function touchLuaSpr()
       
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
  
    sceneGame:addChild(self.dialogLayer,layerNum)

    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:showbuyThingsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,addDescStr,callback,maxNum,itemData,tipStr,oneCost,oneNum)
    local sd=smallDialog:new()
    local dialog=sd:initBuyThingsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,addDescStr,callback,maxNum,itemData,tipStr,oneCost,oneNum)
    return sd
end
function smallDialog:initBuyThingsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,addDescStr,callback,maxNum,itemData,tipStr,oneCost,oneNum)
    self.isTouch=nil
    self.isUseAmi=isuseami

    self.type="buyThingsDialog"

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    if tipStr then
      self.tipStr=tipStr
      self.oneCost=oneCost

      local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
      goldIcon:setAnchorPoint(ccp(1,0))
      goldIcon:setPosition(ccp(size.width/2-5,118))
      dialogBg:addChild(goldIcon)

      local addLb=GetTTFLabel(getlocal(tipStr,{oneCost}),22)
      addLb:setAnchorPoint(ccp(0,0))
      addLb:setPosition(ccp(size.width/2-5,120))
      dialogBg:addChild(addLb,1)
      self.addLb=addLb
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    if true then
      maxNum=maxNum
        self.maxNum=maxNum
        num=maxNum
        
        local itemTb=FormatItem(itemData,false)
        local item=itemTb[1]
        if maxNum and maxNum > 0 and maxNum < num then
          self.maxNum=maxNum
        else
          self.maxNum=num
        end
        
        if item then
            local sprite=G_getItemIcon(item,80,false,layerNum)
            if sprite then
                sprite:setAnchorPoint(ccp(0,0.5))
                sprite:setPosition(25,size.height-160)
                dialogBg:addChild(sprite,2)
            end

            local fontSizes=30
            if G_isLongLanguage()==true then
              fontSizes=25
            end
            local nameLb=GetTTFLabelWrap(item.name,fontSizes,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(25,size.height-65))
            dialogBg:addChild(nameLb,1)
            nameLb:setColor(G_ColorGreen)
            
            local descLb=GetTTFLabelWrap(getlocal(addDescStr,{oneNum}),fontSizes-5,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(ccp(140,size.height-160))
            dialogBg:addChild(descLb,1)


            local height=200
            local numBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
            numBg:setPosition(ccp(size.width/2+20,height))
            numBg:setScaleY(100/numBg:getContentSize().height)
            numBg:setScaleX(size.width/numBg:getContentSize().width)
            dialogBg:addChild(numBg)

            self.useNum=1
            self.numLb=GetTTFLabel(getlocal("scheduleChapter",{self.useNum,self.maxNum}),40)
            self.numLb:setAnchorPoint(ccp(0.5,0.5))
            self.numLb:setPosition(ccp(size.width/2,height))
            dialogBg:addChild(self.numLb,1)


            local scale=1
            self.reduceSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp1:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp1:setPosition(ccp(150,height))
            self.reduceSp1:setScale(scale)
            dialogBg:addChild(self.reduceSp1,1)
            self.reduceSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp2:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp2:setPosition(ccp(150,height))
            self.reduceSp2:setScale(scale)
            dialogBg:addChild(self.reduceSp2,1)
            

            self.increaseSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp1:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp1:setPosition(ccp(size.width-150,height))
            self.increaseSp1:setRotation(180)
            self.increaseSp1:setScale(scale)
            dialogBg:addChild(self.increaseSp1,1)
            self.increaseSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp2:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp2:setPosition(ccp(size.width-150,height))
            self.increaseSp2:setRotation(180)
            self.increaseSp2:setScale(scale)
            dialogBg:addChild(self.increaseSp2,1)

            self.reduceSp1:setVisible(false)
            self.reduceSp2:setVisible(true)
            self.increaseSp1:setVisible(true)
            self.increaseSp2:setVisible(false)


            local function maxNumHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.useNum=self.maxNum
                self.numLb:setString(getlocal("scheduleChapter",{self.useNum,self.maxNum}))
                -- self.reduceBtn:setEnabled(true)
                -- self.increaseBtn:setEnabled(false)

                self.reduceSp1:setVisible(true)
                self.reduceSp2:setVisible(false)
                self.increaseSp1:setVisible(false)
                self.increaseSp2:setVisible(true)
                if self.addLb then
                  self.addLb:setString(getlocal(self.tipStr,{self.useNum*self.oneCost}))
                end
            end
            local maxNumItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",maxNumHandler,2,getlocal("prop_use_max_num"),30)
            maxNumItem:setScale(0.6)
            local maxNumMenu=CCMenu:createWithItem(maxNumItem)
            maxNumMenu:setPosition(ccp(size.width-70,height))
            maxNumMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(maxNumMenu,1)


            local function useHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                -- print("self.useNum",self.useNum)
                if callback then
                    callback(self.useNum*oneNum)
                end
                self:close()
            end
            local useBtnSize=25
            if G_getCurChoseLanguage()=="ru" then
                useBtnSize=22
            end
            local useItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",useHandler,2,getlocal("use"),useBtnSize)
            -- useItem:setScale(0.8)
            local useMenu=CCMenu:createWithItem(useItem)
            useMenu:setPosition(ccp(size.width/2,80))
            useMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(useMenu,1)

            local function touchLayerHandler(eventType,x,y,touch)
                if eventType=="began" then
                    -- print("eventType",eventType,x,y,touch)
                    local reduceWidth,reduceHeight=self.reduceSp1:getContentSize().width*scale,self.reduceSp1:getContentSize().height*scale
                    local increaseWidth,increaseHeight=self.increaseSp1:getContentSize().width*scale,self.increaseSp1:getContentSize().height*scale
                    local reduceX,reduceY=self.reduceSp1:getPosition()
                    local increaseX,increaseY=self.increaseSp1:getPosition()
                    local rx=(G_VisibleSizeWidth-size.width)/2+reduceX
                    local ry=(G_VisibleSizeHeight-size.height)/2+reduceY
                    local ix=G_VisibleSizeWidth-rx
                    local iy=ry

                    if x>rx-reduceWidth/2 and x<rx+reduceWidth/2 and y>ry-reduceHeight/2 and y<ry+reduceHeight/2 then
                        self.isAdd=false
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    elseif x>ix-increaseWidth/2 and x<ix+increaseWidth/2 and y>iy-increaseHeight/2 and y<iy+increaseHeight/2 then
                        self.isAdd=true
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    end
                    return true
                elseif eventType=="moved" then
                    -- base:removeFromNeedRefresh(self)
                elseif eventType=="ended"  then
                    base:removeFromNeedRefresh(self)
                end
            end
            local touchLayer=CCLayer:create()
            self.dialogLayer:addChild(touchLayer,5)
            touchLayer:setTouchEnabled(true)
            touchLayer:registerScriptTouchHandler(touchLayerHandler,false,-(layerNum-1)*20-5,false)
            local rect=size
            touchLayer:setContentSize(rect)
            touchLayer:setPosition(getCenterPoint(self.dialogLayer))

        end
    end





    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--新的关卡章节通关奖励（标题+提示文字+奖励横向可拖动显示+左右两个按钮）
function smallDialog:showCheckPointPassReward(title,tipStr,rewardTb,leftBtnTb,rightBtnTb,layerNum)
    local sd=smallDialog:new()
    sd:initCheckPointPassReward(title,tipStr,rewardTb,leftBtnTb,rightBtnTb,layerNum)
end

function smallDialog:initCheckPointPassReward(title,tipStr,rewardTb,leftBtnTb,rightBtnTb,layerNum)
    self.isTouch=nil
    self.isUseAmi=true

    
    local function tmpFunc()
      
    end
    local dialogBg = LuaCCSprite:createWithSpriteFrameName("optimize_panel2.png",tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local sizeWidth = dialogBg:getContentSize().width
    local sizeHeight = dialogBg:getContentSize().height

    local theMenu = CCMenu:create()
    if leftBtnTb then
        local function leftBtnClick()
            PlayEffect(audioCfg.mouseClick)
            if leftBtnTb.callback then
              leftBtnTb.callback()  
            end
            self:close()
        end
        local leftItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",leftBtnClick,nil,leftBtnTb.str,25,nil,8)
        theMenu:addChild(leftItem)
    end

    if rightBtnTb then
        local function rightBtnClick()
            PlayEffect(audioCfg.mouseClick)
            if rightBtnTb.callback then
              rightBtnTb.callback()  
            end
            self:close()
        end
        local rightItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",rightBtnClick,nil,rightBtnTb.str,25,nil,8)
        theMenu:addChild(rightItem)
    end
    theMenu:alignItemsHorizontallyWithPadding(50)
    theMenu:setPosition(ccp(sizeWidth/2,-80))
    theMenu:setTouchPriority(-(layerNum-1)*20-3)
    self.bgLayer:addChild(theMenu)

    local tv
    if rewardTb and SizeOfTable(rewardTb) > 0 then
      local rewardNameFontSize,rewardNameFontColor = 18,ccc3(211,211,211)
      local rewardNumFontSize,rewardNumFontColor = 18,ccc3(255,255,255)
      local len = SizeOfTable(rewardTb)
      if len > 3 then
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(rewardTb)
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(150,100)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                cell:setAnchorPoint(ccp(0,0))
                local item=rewardTb[idx+1]
                if item then
                    local function checkIfClickEnable(tag,object)
                        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                            return true
                        end
                        return false
                    end
                    local iconSp=G_getItemIcon(item,80,true,layerNum,checkIfClickEnable)--这里不再直接传self.tv是因为self.tv == nil
                    iconSp:setAnchorPoint(ccp(0.5,0.5))
                    iconSp:setPosition(ccp(40,50))
                    cell:addChild(iconSp)
                    iconSp:setTouchPriority(-(layerNum-1)*20-2)


                    local nameLb = GetTTFLabelWrap(item.name,rewardNameFontSize,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0.5,1))
                    nameLb:setPosition(ccp(40, 0))
                    cell:addChild(nameLb)

                    local numLb = GetTTFLabel("x"..item.num,rewardNumFontSize)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(ccp(iconSp:getContentSize().width-10, 5))
                    iconSp:addChild(numLb)
                    numLb:setColor(rewardNumFontColor)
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
        local hd=LuaEventHandler:createHandler(tvCallBack)
        tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(sizeWidth - 160,150),nil)
        tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
        tv:setPosition(ccp(80,sizeHeight - 200))
        self.bgLayer:addChild(tv,2)
        tv:setMaxDisToBottomOrTop(120)
      else
        local oneLen = 150
        local firstX = (sizeWidth - oneLen * len)/2
        local iconX
        for i=1,len do
            local item=rewardTb[i]
            if item then
                iconX = (i-1) * oneLen + firstX + oneLen/2
                local function checkIfClickEnable(tag,object)
                    return true
                end
                local iconSp=G_getItemIcon(item,80,true,layerNum,checkIfClickEnable)
                iconSp:setPosition(ccp(iconX,sizeHeight - 120))
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                self.bgLayer:addChild(iconSp)
                iconSp:setTouchPriority(-(layerNum-1)*20-2)


                local nameLb = GetTTFLabelWrap(item.name,rewardNameFontSize,CCSize(oneLen,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5,1))
                nameLb:setPosition(ccp(iconX, 70))
                self.bgLayer:addChild(nameLb)

                local numLb = GetTTFLabel("x"..item.num,rewardNumFontSize)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(iconSp:getContentSize().width-10, 5))
                iconSp:addChild(numLb)
                numLb:setColor(rewardNumFontColor)
            end
        end

      end

    end


    if tipStr then
      local tipFontSize,tipFontColor = 20,ccc3(205,253,255)
      local tipLb = GetTTFLabelWrap(tipStr,tipFontSize,CCSize(sizeWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
      tipLb:setAnchorPoint(ccp(0.5,0))
      tipLb:setPosition(ccp(sizeWidth/2,sizeHeight - 60))
      self.bgLayer:addChild(tipLb,2)
      tipLb:setColor(tipFontColor)

    end

    if title then
      local titleBg = CCSprite:createWithSpriteFrameName("optimize_panel2TitleBg.png")
      titleBg:setAnchorPoint(ccp(0.5,0))
      titleBg:setPosition(ccp(sizeWidth/2,sizeHeight-12))
      self.bgLayer:addChild(titleBg)

      if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() == "tw" then
        local titleWordImage = CCSprite:createWithSpriteFrameName("story_passWord_"..G_getCurChoseLanguage()..".png")
        titleWordImage:setAnchorPoint(ccp(0.5,0))
        titleWordImage:setPosition(ccp(titleBg:getContentSize().width/2,10))
        titleBg:addChild(titleWordImage)
      else
        local titleFontSize,titleFontColor = 24,ccc3(205,253,255)
        local titleLb = GetTTFLabelWrap(title,titleFontSize,CCSize(sizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(titleLb)
        titleLb:setColor(titleFontColor)
      end
    end

    self.bgSize=CCSizeMake(sizeWidth,sizeHeight)
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

--关卡某一关通关奖励显示
function smallDialog:showChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
    local sd=smallDialog:new()
    sd:initChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
end

function smallDialog:initChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
    self.isTouch=nil
    self.isUseAmi=true

    local sizeWidth = 550
    local sizeHeight = 120
    local function tmpFunc()
      
    end
    -- "TankInforPanel.png",CCRect(130, 50, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local theMenu = CCMenu:create()
    if callbackTb then
      for k,v in pairs(callbackTb) do
        local function btnClick()
            PlayEffect(audioCfg.mouseClick)
            if v.callback then
              v.callback()  
            end
            self:close()
        end
        local theItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnClick,nil,v.str,nil,nil,7)
        theMenu:addChild(theItem)
      end
    end
    theMenu:alignItemsHorizontallyWithPadding(50)
    theMenu:setPosition(ccp(sizeWidth/2,60))
    theMenu:setTouchPriority(-(layerNum-1)*20-3)
    self.bgLayer:addChild(theMenu)

    if rewardTb and SizeOfTable(rewardTb) > 0 then
      local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("optimize_panelConBg.png",CCRect(49, 49, 2, 2),tmpFunc)
      local rewardBgHeight = 90
      
      local nameSize,nameColor = 20,ccc3(140,221,255)--5
      local descSize,descColor = 18,ccc3(211,211,211)--6
      for k,v in pairs(rewardTb) do
        local itemIcon = G_getItemIcon(v,100)
        itemIcon:setPosition(ccp(60,rewardBgHeight))
        rewardBg:addChild(itemIcon)

        
        local itemNameLb = GetTTFLabel(v.name,nameSize)
        itemNameLb:setAnchorPoint(ccp(0,1))
        itemNameLb:setPosition(ccp(120,rewardBgHeight + 50))
        rewardBg:addChild(itemNameLb)
        itemNameLb:setColor(nameColor)

        local descStr=""
        if v.type=="am" and v.key~="exp" then
          descStr = v.desc
        else
          descStr = getlocal(v.desc)
        end
        
        local itemDescLb = GetTTFLabelWrap(descStr,descSize,CCSize(sizeWidth - 170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        itemDescLb:setAnchorPoint(ccp(0,0))
        itemDescLb:setPosition(ccp(120,rewardBgHeight-50))
        rewardBg:addChild(itemDescLb)
        itemDescLb:setColor(descColor)

        local itemNameH = itemNameLb:getPositionY() - itemNameLb:getContentSize().height - 10
        local itemDescH = itemDescLb:getPositionY() + itemDescLb:getContentSize().height
        if itemDescH > itemNameH then
          local moveY = itemDescH - itemNameH
          itemDescLb:setPosition(ccp(120,itemDescLb:getPositionY() - moveY))
        end
        rewardBgHeight = rewardBgHeight + 90
      end
      rewardBg:setContentSize(CCSizeMake(sizeWidth-10,rewardBgHeight))
      self.bgLayer:addChild(rewardBg)
      rewardBg:setAnchorPoint(ccp(0.5,0))
      rewardBg:setPosition(ccp(sizeWidth/2,sizeHeight))
      sizeHeight = sizeHeight + rewardBgHeight + 20
    end


    if tipStr then
      local tipSize,tipColor = 20,ccc3(101,227,254)--4
      local tipLb = GetTTFLabelWrap(tipStr,tipSize,CCSize(sizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
      tipLb:setAnchorPoint(ccp(0,0))
      tipLb:setPosition(ccp(30,sizeHeight))
      self.bgLayer:addChild(tipLb,2)
      tipLb:setColor(tipColor)

      sizeHeight = sizeHeight + tipLb:getContentSize().height + 10
    end

    if title then
      local titleBg
      if bgSrc == "optimize_panel.png" then
          titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("optimize_panelTitleBg.png",CCRect(79, 23, 2, 2),tmpFunc)
          titleBg:setContentSize(CCSizeMake(sizeWidth-210,48))
          self.bgLayer:addChild(titleBg)
      end
      local titleSize,titleColor = 20,ccc3(101,227,254)--4
      local titleLb = GetTTFLabelWrap(title,titleSize,CCSize(sizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setColor(titleColor)
      if titleBg then
        titleLb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(titleLb)
        sizeHeight = sizeHeight + titleBg:getContentSize().height + 20
        titleBg:setPosition(ccp(sizeWidth/2,sizeHeight - 23))
      else
        titleLb:setPosition(ccp(sizeWidth/2,sizeHeight + titleLb:getContentSize().height/2))
        self.bgLayer:addChild(titleLb)
        sizeHeight = sizeHeight + titleLb:getContentSize().height + 20
      end
    end

    self.bgSize=CCSizeMake(sizeWidth,sizeHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchDialog()
      PlayEffect(audioCfg.mouseClick)
      self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end


--关卡未领取通关奖励显示
function smallDialog:showAllChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
    local sd=smallDialog:new()
    sd:initAllChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
end

function smallDialog:initAllChapterPassReward(bgSrc,inRect,title,tipStr,rewardTb,callbackTb,layerNum)
    self.isTouch=nil
    self.isUseAmi=true

    local sizeWidth = 550
    local sizeHeight = 120
    local function tmpFunc()
      
    end
    -- "TankInforPanel.png",CCRect(130, 50, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local theMenu = CCMenu:create()
    if callbackTb then
      for k,v in pairs(callbackTb) do
        local function btnClick()
            PlayEffect(audioCfg.mouseClick)
            if v.callback then
              v.callback()  
            end
            self:close()
        end
        local theItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",btnClick,nil,v.str,nil,nil,7)
        theMenu:addChild(theItem)
      end
    end
    theMenu:alignItemsHorizontallyWithPadding(50)
    theMenu:setPosition(ccp(sizeWidth/2,60))
    theMenu:setTouchPriority(-(layerNum-1)*20-3)
    self.bgLayer:addChild(theMenu)

    if rewardTb and SizeOfTable(rewardTb) > 0 then
      local rewardNameFontSize,rewardNameFontColor = 18,ccc3(211,211,211)
      local rewardNumFontSize,rewardNumFontColor = 18,ccc3(255,255,255)
      local len = SizeOfTable(rewardTb)
      
      local bgH = math.ceil(len/5) * 90 + 10

      local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("optimize_panelConBg.png",CCRect(49, 49, 2, 2),tmpFunc)
      rewardBg:setContentSize(CCSizeMake(sizeWidth-10,bgH))
      self.bgLayer:addChild(rewardBg)
      rewardBg:setAnchorPoint(ccp(0.5,0))
      rewardBg:setPosition(ccp(sizeWidth/2,sizeHeight))

      sizeHeight = sizeHeight + bgH + 10

      local oneLen = 105
      local singleNum = len
      if len > 5 then
        singleNum = 5
      end 
      local firstX = (sizeWidth - oneLen * singleNum)/2
      local firstY = bgH - 5
      local iconX,iconY
      for i=1,len do
          local item=rewardTb[i]
          if item then
              local index = i%5
              if index == 0 then
                index = 5
              end
              iconX = (index-1) * oneLen + firstX + oneLen/2
              local function checkIfClickEnable(tag,object)
                  return true
              end
              local iconSp=G_getItemIcon(item,80,true,layerNum,checkIfClickEnable)
              iconSp:setPosition(ccp(iconX,firstY - 45))
              iconSp:setAnchorPoint(ccp(0.5,0.5))
              rewardBg:addChild(iconSp)
              iconSp:setTouchPriority(-(layerNum-1)*20-2)


              -- local nameLb = GetTTFLabelWrap(item.name,rewardNameFontSize,CCSize(oneLen,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
              -- nameLb:setAnchorPoint(ccp(0.5,1))
              -- nameLb:setPosition(ccp(iconX, 70))
              -- self.bgLayer:addChild(nameLb)

              local numLb = GetTTFLabel("x"..item.num,rewardNumFontSize)
              numLb:setAnchorPoint(ccp(1,0))
              numLb:setPosition(ccp(iconSp:getContentSize().width-10, 5))
              iconSp:addChild(numLb)
              numLb:setColor(rewardNumFontColor)
          end
          if i % 5 == 0 then
            firstY = firstY - 90
          end
      end
    end


    if tipStr then
      local tipSize,tipColor = 20,ccc3(101,227,254)--4
      local tipLb = GetTTFLabelWrap(tipStr,tipSize,CCSize(sizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
      tipLb:setAnchorPoint(ccp(0,0))
      tipLb:setPosition(ccp(30,sizeHeight))
      self.bgLayer:addChild(tipLb,2)
      tipLb:setColor(tipColor)

      sizeHeight = sizeHeight + tipLb:getContentSize().height + 10
    end

    if title then
      local titleBg
      if bgSrc == "optimize_panel.png" then
          titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("optimize_panelTitleBg.png",CCRect(79, 23, 2, 2),tmpFunc)
          titleBg:setContentSize(CCSizeMake(sizeWidth-210,48))
          self.bgLayer:addChild(titleBg)
      end
      local titleSize,titleColor = 20,ccc3(101,227,254)--4
      local titleLb = GetTTFLabelWrap(title,titleSize,CCSize(sizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setColor(titleColor)
      if titleBg then
        titleLb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(titleLb)
        sizeHeight = sizeHeight + titleBg:getContentSize().height + 20
        titleBg:setPosition(ccp(sizeWidth/2,sizeHeight - 23))
      else
        titleLb:setPosition(ccp(sizeWidth/2,sizeHeight + titleLb:getContentSize().height/2))
        self.bgLayer:addChild(titleLb)
        sizeHeight = sizeHeight + titleLb:getContentSize().height + 20
      end
    end

    self.bgSize=CCSizeMake(sizeWidth,sizeHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchDialog()
      PlayEffect(audioCfg.mouseClick)
      self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end


--isPublic 是否是公用版本
function smallDialog:showUsePropsDialog2(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,callback,maxNum,isPublic,tipStr,oneCost,btnStr)
    local sd=smallDialog:new()
    local dialog=sd:initUsePropsDialog2(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,callback,maxNum,isPublic,tipStr,oneCost,btnStr)
    return sd
end
function smallDialog:initUsePropsDialog2(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,callback,maxNum,isPublic,tipStr,oneCost,btnStr)
    self.isTouch=nil
    self.isUseAmi=isuseami

    self.type="usePropsDialog"

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    if tipStr then
      self.tipStr=tipStr
      self.oneCost=oneCost
      local addLb=GetTTFLabel(getlocal(tipStr,{oneCost}),22)
      addLb:setAnchorPoint(ccp(0.5,0))
      addLb:setPosition(ccp(size.width/2,120))
      dialogBg:addChild(addLb,1)
      self.addLb=addLb
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local pid = award.key
    -- if pid and propCfg[pid] then
        local id=tonumber(pid) or tonumber(RemoveFirstChar(pid))
        local num=bagVoApi:getItemNumId(id)
        if isPublic then
            self.maxNum=maxNum
            num=maxNum
        end
        
        local itemData={p={}}
        itemData.p[pid]=num
        local itemTb=FormatItem(itemData,false)
        local item=award--itemTb[1]
        if maxNum and maxNum > 0 and maxNum < num then
          self.maxNum=maxNum
        else
          self.maxNum=num
        end
        
        if item then
            local sprite=G_getItemIcon(award,100)--bagVoApi:getItemIcon(pid)
            if sprite then
                sprite:setAnchorPoint(ccp(0,0.5))
                sprite:setPosition(25,size.height-160)
                dialogBg:addChild(sprite,2)
            end

            local fontSizes=30
            if G_isLongLanguage()==true then
              fontSizes=25
            end
            local nameLb=GetTTFLabelWrap(item.name,fontSizes,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(25,size.height-65))
            dialogBg:addChild(nameLb,1)
            nameLb:setColor(G_ColorGreen)
            
            local descLb=GetTTFLabelWrap(getlocal(item.desc),fontSizes-5,CCSize(self.bgSize.width-150-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(ccp(140,size.height-160))
            dialogBg:addChild(descLb,1)


            local height=200
            local numBg=CCSprite:createWithSpriteFrameName("groupSelf.png")
            numBg:setPosition(ccp(size.width/2+20,height))
            numBg:setScaleY(100/numBg:getContentSize().height)
            numBg:setScaleX(size.width/numBg:getContentSize().width)
            dialogBg:addChild(numBg)

            self.useNum=1
            self.numLb=GetTTFLabel(getlocal("scheduleChapter",{self.useNum,self.maxNum}),40)
            self.numLb:setAnchorPoint(ccp(0.5,0.5))
            self.numLb:setPosition(ccp(size.width/2,height))
            dialogBg:addChild(self.numLb,1)


            local scale=1
            self.reduceSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp1:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp1:setPosition(ccp(150,height))
            self.reduceSp1:setScale(scale)
            dialogBg:addChild(self.reduceSp1,1)
            self.reduceSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.reduceSp2:setAnchorPoint(ccp(0.5,0.5))
            self.reduceSp2:setPosition(ccp(150,height))
            self.reduceSp2:setScale(scale)
            dialogBg:addChild(self.reduceSp2,1)

            self.increaseSp1=CCSprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp1:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp1:setPosition(ccp(size.width-150,height))
            self.increaseSp1:setRotation(180)
            self.increaseSp1:setScale(scale)
            dialogBg:addChild(self.increaseSp1,1)
            self.increaseSp2=GraySprite:createWithSpriteFrameName("leftBtnGreen.png")
            self.increaseSp2:setAnchorPoint(ccp(0.5,0.5))
            self.increaseSp2:setPosition(ccp(size.width-150,height))
            self.increaseSp2:setRotation(180)
            self.increaseSp2:setScale(scale)
            dialogBg:addChild(self.increaseSp2,1)

            self.reduceSp1:setVisible(false)
            self.reduceSp2:setVisible(true)
            self.increaseSp1:setVisible(true)
            self.increaseSp2:setVisible(false)


            local function maxNumHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.useNum=self.maxNum
                self.numLb:setString(getlocal("scheduleChapter",{self.useNum,self.maxNum}))
                -- self.reduceBtn:setEnabled(true)
                -- self.increaseBtn:setEnabled(false)

                self.reduceSp1:setVisible(true)
                self.reduceSp2:setVisible(false)
                self.increaseSp1:setVisible(false)
                self.increaseSp2:setVisible(true)
                if self.addLb then
                  self.addLb:setString(getlocal(self.tipStr,{self.useNum*self.oneCost}))
                end
            end
            local maxNumItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",maxNumHandler,2,getlocal("prop_use_max_num"),30)
            maxNumItem:setScale(0.6)
            local maxNumMenu=CCMenu:createWithItem(maxNumItem)
            maxNumMenu:setPosition(ccp(size.width-70,height))
            maxNumMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(maxNumMenu,1)


            local function useHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                -- print("self.useNum",self.useNum)
                if callback then
                    callback(self.useNum)
                end
                self:close()
            end
            local useBtnSize=25
            if G_getCurChoseLanguage()=="ru" then
                useBtnSize=22
            end
            btnStr=btnStr or getlocal("use")
            local useItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",useHandler,2,btnStr,useBtnSize)
            -- useItem:setScale(0.8)
            local useMenu=CCMenu:createWithItem(useItem)
            useMenu:setPosition(ccp(size.width/2,80))
            useMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(useMenu,1)

            local function touchLayerHandler(eventType,x,y,touch)
                if eventType=="began" then
                    -- print("eventType",eventType,x,y,touch)
                    local reduceWidth,reduceHeight=self.reduceSp1:getContentSize().width*scale,self.reduceSp1:getContentSize().height*scale
                    local increaseWidth,increaseHeight=self.increaseSp1:getContentSize().width*scale,self.increaseSp1:getContentSize().height*scale
                    local reduceX,reduceY=self.reduceSp1:getPosition()
                    local increaseX,increaseY=self.increaseSp1:getPosition()
                    local rx=(G_VisibleSizeWidth-size.width)/2+reduceX
                    local ry=(G_VisibleSizeHeight-size.height)/2+reduceY
                    local ix=G_VisibleSizeWidth-rx
                    local iy=ry

                    if x>rx-reduceWidth/2 and x<rx+reduceWidth/2 and y>ry-reduceHeight/2 and y<ry+reduceHeight/2 then
                        self.isAdd=false
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    elseif x>ix-increaseWidth/2 and x<ix+increaseWidth/2 and y>iy-increaseHeight/2 and y<iy+increaseHeight/2 then
                        self.isAdd=true
                        self.fastTickIndex=0
                        base:addNeedRefresh(self)
                    end
                    return true
                elseif eventType=="moved" then
                    -- base:removeFromNeedRefresh(self)
                elseif eventType=="ended"  then
                    base:removeFromNeedRefresh(self)
                end
            end
            local touchLayer=CCLayer:create()
            self.dialogLayer:addChild(touchLayer,5)
            touchLayer:setTouchEnabled(true)
            touchLayer:registerScriptTouchHandler(touchLayerHandler,false,-(layerNum-1)*20-5,false)
            local rect=size
            touchLayer:setContentSize(rect)
            touchLayer:setPosition(getCenterPoint(self.dialogLayer))

        end
    -- end





    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end


function smallDialog:showADResRefreshSureDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,sureCallBack)
    local sd=smallDialog:new()
    sd:initADResRefreshSureDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,sureCallBack)
end

function smallDialog:initADResRefreshSureDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,sureCallBack)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    local titleSize = 26
    local fontSize = 22
    local contentFontSize = 24
    local posX=self.bgSize.width/2
    local titleLb=GetTTFLabel(title,titleSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(ccc3(183,247,255))

    local contentLb = GetTTFLabelWrap(content,contentFontSize,CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    contentLb:setAnchorPoint(ccp(0.5,1))
    contentLb:setPosition(ccp(posX,self.bgSize.height-115))
    dialogBg:addChild(contentLb,2)
    contentLb:setColor(G_ColorBlue)

    local checkBox
    local isCheck = false
    local function selectAutoExchangeHandler()

        if checkBox then
            if isCheck==false then
                isCheck = true
            else
                isCheck = false
            end
            checkBox:setVisible(isCheck)
        end
        do return end
    end
    checkBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",selectAutoExchangeHandler)
    checkBox:setAnchorPoint(ccp(0.5,0.5))
    checkBox:setPosition(ccp(self.bgSize.width/2-90,150))
    checkBox:setTouchPriority(-(layerNum-1)*20-3)
    checkBox:setVisible(isCheck)
    dialogBg:addChild(checkBox,4)

    local uncheckBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",selectAutoExchangeHandler)
    uncheckBox:setAnchorPoint(ccp(0.5,0.5))
    uncheckBox:setPosition(ccp(self.bgSize.width/2-90,150))
    uncheckBox:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(uncheckBox,3)

    local onKeyLb = GetTTFLabelWrap(getlocal("allianceDomain_refreshNotTipAgain"),fontSize,CCSizeMake(self.bgSize.width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    onKeyLb:setAnchorPoint(ccp(0,0.5))
    onKeyLb:setPosition(ccp(uncheckBox:getPositionX()+uncheckBox:getContentSize().width/2+10,150))
    dialogBg:addChild(onKeyLb)
    
    local btnMenu=CCMenu:create()
    -- 确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if sureCallBack then
          sureCallBack(isCheck)
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("confirm"),24,11)
    local lb=tolua.cast(sureItem:getChildByTag(11),"CCLabelTTF")
    if(lb)then
        lb:setColor(ccc3(205,253,255))
    end
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    btnMenu:addChild(sureItem)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,nil,getlocal("cancel"),24,11)
    lb=tolua.cast(closeBtnItem:getChildByTag(11),"CCLabelTTF")
    if(lb)then
        lb:setColor(ccc3(205,253,255))
    end
    closeBtnItem:setAnchorPoint(ccp(0.5,0.5))
    btnMenu:addChild(closeBtnItem)

    btnMenu:alignItemsHorizontallyWithPadding(120)
    btnMenu:setPosition(ccp(self.bgSize.width/2,60))
    btnMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(btnMenu,2) 
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end



function smallDialog:showSetNumDialog(bgSrc,size,inRect,isuseami,layerNum,numLen,sureCallBack,titleStr,tipStr,selectNum)
    local sd=smallDialog:new()
    sd:initSetNumDialog(bgSrc,size,inRect,isuseami,layerNum,numLen,sureCallBack,titleStr,tipStr,selectNum)
end

function smallDialog:initSetNumDialog(bgSrc,size,inRect,isuseami,layerNum,numLen,sureCallBack,titleStr,tipStr,selectNum)
    self.isTouch=nil
    self.isUseAmi=isuseami
    self.bgSize=size
    local function tmpFunc()
      
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.bgLayer:setContentSize(self.bgSize)

    self.dialogLayer=CCLayer:create() 
    local function close()
        PlayEffect(audioCfg.mouseClick)    
        return self:close()
     end
    local closeBtnItem
    if bgSrc == "aD_smallBg.png" then
      closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    else
      closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)      
    end
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-8,size.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)
    
    local function tthandler()
    
    end
    local numStr=""
    if selectNum then
      numStr = tostring(selectNum)
    end
    local function callBackUserNameHandler(fn,eB,str,type)
       if str~=nil then
           numStr=str
        end
    end
    
    local accountBox=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),tthandler)
    accountBox:setContentSize(CCSize(200,60))
    accountBox:setPosition(ccp(size.width/2,size.height/2))
    self.bgLayer:addChild(accountBox)
 
    local targetBoxLabel=GetTTFLabel(numStr,G_textSize)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,accountBox:getContentSize().height/2))
    local customEditAccountBox=customEditBox:new()
    customEditAccountBox:init(accountBox,targetBoxLabel,"inputNameBg.png",nil,-(layerNum-1)*20-4,numLen,callBackUserNameHandler,nil,CCEditBox.kEditBoxInputModeNumeric)
    
    local titleLb
    if bgSrc == "aD_smallBg.png" then
      titleLb=GetTTFLabel((titleStr ~= nil and titleStr or getlocal("youhua_setNum")),G_getLS(24,20))
      titleLb:setColor(G_subTitleColor)
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-24))
    else
      titleLb=GetTTFLabel((titleStr ~= nil and titleStr or getlocal("youhua_setNum")),G_getLS(24,20))
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-25))
    end
    self.bgLayer:addChild(titleLb)

    local tipLb=GetTTFLabelWrap((tipStr ~= nil and tipStr or getlocal("youhua_setNumTip")),G_textSize,CCSize(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setPosition(ccp(size.width/2,size.height/2 + 50))
    self.bgLayer:addChild(tipLb)
    
    local function sureFun()
        if numStr and tonumber(numStr) and tonumber(numStr) > 0 then
            self:close()
            sureCallBack(tonumber(numStr))
        else
           smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_input_error"),28)
        end
    end

    local sureItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureFun,nil,getlocal("confirm"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,70))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4);
    self.bgLayer:addChild(sureMenu)
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

function smallDialog:showShamRaidDialog(reportTbs,layerNum)
      local sd=smallDialog:new()
      sd:initShamRaidDialog(reportTbs,layerNum)
end

--params 参数 关卡扫荡中包含(raidType 1 关卡扫荡 0补给线扫荡... )
function smallDialog:initShamRaidDialog(reportTbs,layerNum)
    self.isUseAmi=true

    local function touchHander()
    
    end
    local size = CCSizeMake(620,800)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    
    local titleLb=GetTTFLabel(getlocal("sham_fightManyTitle"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)
    
    local tvHeight=530
    local cellWidth=size.width-40
    local isMoved=false
    local isEnd=true
    if SizeOfTable(reportTbs)>1 then
        isEnd=false
    end
    local function addMessage(reportContent,endFlag)
      local isWin = false
      local award = {}

      if reportContent.r then
        award=FormatItem(reportContent.r) or {}
        -- for k,v in pairs(award) do
        --     G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
        -- end
      end
      if reportContent~=nil and reportContent.w~=nil then
          if reportContent.w==1 then
              isWin = true
              if endFlag == true then
                local tarvictory = reportContent.tarvictory
                if tarvictory>=10 then
                    local message={key="arena_fightNumDesc8",param={reportContent.p[2][1],reportContent.p[1][1],tarvictory}}
                    chatVoApi:sendSystemMessage(message)   
                end
              end
          end
          table.insert(self.message,{isWin,award})
      end
    end 
    self.message = {}
    addMessage(reportTbs[1],isEnd)


    local endLb=GetTTFLabelWrap(getlocal("sham_fightEndTip"),G_getLS(24,18),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    endLb:setColor(G_ColorYellowPro)
    endLb:setAnchorPoint(ccp(0.5,0))
    endLb:setPosition(size.width/2,130)
    dialogBg:addChild(endLb)
    endLb:setVisible(isEnd)                     

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if self.message and type(self.message)=="table" then
                return SizeOfTable(self.message)
            else
                return 1
            end
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth,150)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local win=false
            local award={}
            if self.message[idx+1] then
              if type(self.message[idx+1]) == "table" and SizeOfTable(self.message[idx+1]) == 2 then
                  win=self.message[idx+1][1]
                  award=self.message[idx+1][2]
              end
            end
            if win ~= nil  and award ~= nil then
                local function nilFunc()
                end

                local sprieBg=LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",CCRect(20, 20, 10, 10),nilFunc)
                sprieBg:setContentSize(CCSizeMake(cellWidth,140))
                sprieBg:setAnchorPoint(ccp(0.5,1))
                sprieBg:setPosition(ccp(cellWidth/2,150))
                cell:addChild(sprieBg,1)

                if idx > 0 then
                  local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
                  lineSp:setScale(cellWidth/lineSp:getContentSize().width)
                  lineSp:setPosition(ccp(cellWidth/2,155))
                  cell:addChild(lineSp,2)
                end

                local centerH = 150 - sprieBg:getContentSize().height/2

                local timesLb=GetTTFLabel(getlocal("sham_fightManyMsg",{idx+1}),24)
                timesLb:setAnchorPoint(ccp(0,0.5))
                timesLb:setPosition(10,centerH)
                cell:addChild(timesLb,3)
                
                local resultLb=GetTTFLabel(win == true and getlocal("fight_content_result_win") or getlocal("fight_content_result_defeat"),24)
                resultLb:setAnchorPoint(ccp(0,0.5))
                resultLb:setPosition(10+timesLb:getContentSize().width,centerH)
                cell:addChild(resultLb,4)
                resultLb:setColor(win == true and G_ColorGreen or G_ColorRed)

                for k,v in pairs(award) do
                  if v then
                    local itemIcon = G_getItemIcon(v,100,true,layerNum+1,nil,nil,nil,nil,nil,true)
                    if itemIcon then
                      itemIcon:setAnchorPoint(ccp(0.5,0.5))
                      itemIcon:setTouchPriority(-(layerNum-1)*20-3)
                      itemIcon:setPosition(cellWidth - 70, centerH)
                      cell:addChild(itemIcon,5)
                    end
                  end
                end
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
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,170))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    self.refreshData.tableView = self.tv

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function () end)
    bottomforbidSp:setContentSize(CCSize(size.width,130))
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setOpacity(0)
    dialogBg:addChild(bottomforbidSp)
    
    local btnItem
    local function cancleHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if isEnd==true then
            --addReward
            for k,v in pairs(reportTbs) do
                if v.r then
                  local award=FormatItem(v.r) or {}
                  for k,v in pairs(award) do
                      G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                  end
                end
            end
            self:close()
        elseif isEnd==false then
            if self and self.bgLayer and self.tv then
                self.bgLayer:stopAllActions()
                self.message={}
                if type(reportTbs)=="table" then
                  local len = SizeOfTable(reportTbs)
                  for i=1,len do
                    if reportTbs[i] ~= nil then
                      if i == len then
                        addMessage(reportTbs[i],true)
                      else
                        addMessage(reportTbs[i],false)
                      end
                    end
                  end
                end
                endLb:setVisible(true)
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                recordPoint.y=0
                self.tv:recoverToRecordPoint(recordPoint)
                tolua.cast(btnItem:getChildByTag(11),"CCLabelTTF"):setString(getlocal("fight_close"))
            end
            isEnd=true
        end
    end

    btnItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,isEnd == true and getlocal("fight_close") or getlocal("gemCompleted"),25,11)
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(ccp(size.width/2,80))
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(btnMenu)

    
    

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))


    if isEnd == false then
        local acArr=CCArray:create()
        for k,v in pairs(reportTbs) do
            if k>1 then
                local function showNextMsg()
                    if self and self.tv then
                        if k==SizeOfTable(reportTbs) then
                            tolua.cast(btnItem:getChildByTag(11),"CCLabelTTF"):setString(getlocal("fight_close"))
                            isEnd=true
                            endLb:setVisible(true)
                        end
                        addMessage(v,isEnd)
                        self.tv:insertCellAtIndex(k-1)
                    end
                end
                local callFunc1=CCCallFuncN:create(showNextMsg)
                local delay=CCDelayTime:create(1)

                acArr:addObject(delay)
                acArr:addObject(callFunc1)
            end
        end
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end

end

function smallDialog:showSEmasterPosDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,descTb)
    local sd=smallDialog:new()
    sd:initSEmasterPosDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,descTb)
end

function smallDialog:initSEmasterPosDialog(bgSrc,size,inRect,isuseami,layerNum,title,content,descTb)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(self.bgSize)
    
    local posX=self.bgSize.width/2
    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(posX,self.bgSize.height-23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb,1)


    local contentLb = GetTTFLabelWrap(content,G_getLS(22,18),CCSizeMake(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    contentLb:setAnchorPoint(ccp(0.5,1))
    contentLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-60))
    dialogBg:addChild(contentLb,2)

    local startPosY = contentLb:getPositionY() - contentLb:getContentSize().height - 15

    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14,14,2,2),tmpFunc)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-12,startPosY - 100))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(ccp(self.bgSize.width/2, startPosY))
    dialogBg:addChild(blackBg)

    startPosY = startPosY - 10
    if descTb then
      for i=1,SizeOfTable(descTb) do
        local descLb = GetTTFLabelWrap(descTb[i][1],G_getLS(20,16),CCSizeMake(G_getW(blackBg)-75,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(60,startPosY - descLb:getContentSize().height/2))
        dialogBg:addChild(descLb)

        if descTb[i][2] == 1 then
            local iconSp=CCSprite:createWithSpriteFrameName("newUI_checkFlag_2.png")
            iconSp:setPosition(ccp(30,descLb:getPositionY()))
            dialogBg:addChild(iconSp)
            descLb:setColor(G_ColorGreenLine)
        else
            descLb:setColor(G_ColorRed)
        end
        startPosY = startPosY - descLb:getContentSize().height - 10
      end
    end
    
    local btnMenu=CCMenu:create()
    -- 确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("confirm"),G_getLS(20,16),11)
    sureItem:setAnchorPoint(ccp(0.5,0.5))
    btnMenu:addChild(sureItem)

    btnMenu:alignItemsHorizontallyWithPadding(120)
    btnMenu:setPosition(ccp(self.bgSize.width/2,55))
    btnMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(btnMenu,2) 

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(self.bgSize.width-30,self.bgSize.height-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,2)
    
    self:show()

    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end


function smallDialog:showSEmasterUnlockDialog(isuseami,layerNum,unlockIndex,masterId)
    local sd=smallDialog:new()
    sd:initSEmasterUnlockDialog(isuseami,layerNum,unlockIndex,masterId)
end

function smallDialog:initSEmasterUnlockDialog(isuseami,layerNum,unlockIndex,masterId)
    self.isTouch=nil
    self.isUseAmi=isuseami

    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(500,320)
    self.bgLayer:setContentSize(self.bgSize)
    
    local unlockIcon = CCSprite:createWithSpriteFrameName("seMaster_unlock"..unlockIndex..".png")
    unlockIcon:setPosition(ccp(80,self.bgSize.height - 100))
    dialogBg:addChild(unlockIcon)

    local lbName=GetTTFLabelWrap(getlocal("superEquip_master_unlock"..unlockIndex),G_t5,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbName:setPosition(140,self.bgSize.height - 70)
    lbName:setAnchorPoint(ccp(0,0.5));
    dialogBg:addChild(lbName,2)
    lbName:setColor(G_textColor)

    
    local lbDescription=GetTTFLabelWrap(superEquipVoApi:getMasterPosUnlockPromptStr(unlockIndex,masterId),G_t6,CCSizeMake(self.bgSize.width - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(30,self.bgSize.height - 170)
    lbDescription:setAnchorPoint(ccp(0,1))
    dialogBg:addChild(lbDescription,2)

    self:show()

    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(G_VisibleSize.width,G_VisibleSize.height)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

--使用数量：可滑动、可手动填写 isPublic 是否是公用版本
function smallDialog:showUsePropsDialogWithSlider(layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
    local sd=smallDialog:new()
    local dialog=sd:initUsePropsDialogWithSlider(layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
    return sd
end

function smallDialog:initUsePropsDialogWithSlider(layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
    local size = CCSizeMake(550,520)
    self.isTouch=true
    self.isUseAmi=true

    self.type="usePropsDialogWithSlider"

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 2, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local titleLb=GetTTFLabel(getlocal("prop_use_type1"),G_t4)
	titleLb:setPosition(ccp(size.width/2,size.height - 10 - titleLb:getContentSize().height/2))
	titleLb:setColor(G_ColorWhite)
	dialogBg:addChild(titleLb,1)

    G_addSp(self.bgLayer,ccp(size.width/2,size.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    if tipStr then
      self.tipStr=tipStr
      self.oneCost=oneCost
      local addLb=GetTTFLabel(getlocal(tipStr,{oneCost}),22)
      addLb:setAnchorPoint(ccp(0.5,0))
      addLb:setPosition(ccp(size.width/2,110))
      dialogBg:addChild(addLb,1)
      self.addLb=addLb
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(size.width-closeBtnItem:getContentSize().width-8,size.height-closeBtnItem:getContentSize().height-8)
    self.bgLayer:addChild(self.closeBtn,2)

    if pid or showItem then
        local num = 0
        if isPublic then
          num=maxNum
        elseif pid then
          local id=tonumber(pid) or tonumber(RemoveFirstChar(pid))
          num=bagVoApi:getItemNumId(id)
        end
        if maxNum and maxNum > 0 and maxNum < num then
          self.maxNum=maxNum
        else
          self.maxNum=num
        end
        
        local item
        if showItem then
          item=showItem
        else
          local itemData={p={}}
          itemData.p[pid]=num
          local itemTb=FormatItem(itemData,false)
          item=itemTb[1]
        end
        
        if item then
            local sprite
            local spY = size.height-110
            if showItem then
              sprite=G_getItemIcon(item,100,false,layerNum)
            else
              sprite=bagVoApi:getItemIcon(pid)
            end
            if sprite then
                sprite:setAnchorPoint(ccp(0.5,0.5))
                sprite:setPosition(size.width/2,spY)
                dialogBg:addChild(sprite,2)
            end

            -- local nameLb=GetTTFLabelWrap(item.name,G_t4,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            -- nameLb:setAnchorPoint(ccp(0,0))
            -- nameLb:setPosition(ccp(140,spY+25))
            -- dialogBg:addChild(nameLb)
            
            -- local descLb=GetTTFLabelWrap(getlocal(item.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            -- descLb:setAnchorPoint(ccp(0,1))
            -- descLb:setPosition(ccp(140,spY))
            -- dialogBg:addChild(descLb)


            local itemNum = GetTTFLabelWrap(getlocal("ownedPropNum",{item.num}),G_t5,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            itemNum:setAnchorPoint(ccp(0.5,1))
            itemNum:setPosition(size.width/2, spY - 60)
            dialogBg:addChild(itemNum)


            local height=220
            -- local areaBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            -- areaBg:setPosition(ccp(size.width/2,height))
            -- areaBg:setOpacity(180)
            -- areaBg:setContentSize(CCSize(size.width-4,120))
            -- dialogBg:addChild(areaBg)

            self.useNum=1
            
            local function sliderTouch(handler,object)
                if newGuidMgr:isNewGuiding() == true then
                    do
                      return
                    end
                end
                
                local count = math.floor(object:getValue())
                self.useNum=count                
                if self.numLb then
                  self.numLb:setString(self.useNum)
                end
                if self.addLb then
                  self.addLb:setString(getlocal(self.tipStr,{self.useNum*self.oneCost}))
                end
            end
            local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
            local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png")
            local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
            local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
            -- slider:setScale(0.8)
            slider:setTouchPriority(-(layerNum-1)*20-3)
            slider:setIsSallow(true)
            
            slider:setMinimumValue(1)
            
            slider:setMaximumValue(self.maxNum)
          
            if propCfg[pid] and propCfg[pid].useType2 and propCfg[pid].useType2 == 2 then
              slider:setValue(self.maxNum)
            else
              slider:setValue(self.useNum)
            end
            slider:setPosition(ccp(size.width/2,height))
            dialogBg:addChild(slider)


            local function resetSliderValue(valueNum)
              if valueNum and valueNum >= 0 then
                slider:setValue(valueNum)
              end
            end

            local function touchNumBg(object,name,tag)
                if self.maxNum then
                  local numLen = string.len(self.maxNum)
                  smallDialog:showSetNumDialog("newUI_bkg2.png", CCSizeMake(550,400),CCRect(268, 50, 2, 1),true,layerNum+1,numLen,resetSliderValue,getlocal("youhua_propNum"),getlocal("youhua_setPropNum"))
                end
            end

            local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
            numBg:setAnchorPoint(ccp(0.5,0.5))
            numBg:setTouchPriority(-(layerNum-1)*20-4)
            numBg:setPosition(size.width/2,height+60)
            dialogBg:addChild(numBg)
            
            self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
            self.numLb:setAnchorPoint(ccp(0.5,0.5))
            self.numLb:setPosition(size.width/2,height+60)
            dialogBg:addChild(self.numLb)
            
            local function touchAdd()
                if newGuidMgr:isNewGuiding() then --新手引导
                        do
                          return
                        end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                slider:setValue(slider:getValue()+1);
            end
            
            local function touchMinus()
                if newGuidMgr:isNewGuiding() then --新手引导
                        do
                          return
                        end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if slider:getValue()-1>0 then
                    slider:setValue(slider:getValue()-1);
                end
            end
            
            local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
            addSp:setPosition(ccp(size.width-35,height))
            dialogBg:addChild(addSp)
            addSp:setTouchPriority(-(layerNum-1)*20-3)
            
            local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
            minusSp:setPosition(ccp(35,height))
            dialogBg:addChild(minusSp)
            minusSp:setTouchPriority(-(layerNum-1)*20-3)

            local function useHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if callback then
                    callback(self.useNum)
                end
                self:close()
            end
            local useBtnSize=25
            if G_getCurChoseLanguage()=="ru" then
                useBtnSize=22
            end
            local btnStr=btnLab or getlocal("use")
            local useItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",useHandler,2,btnStr,useBtnSize)
            local useMenu=CCMenu:createWithItem(useItem)
            if tipStr then
              useMenu:setPosition(ccp(size.width/2,60))
            else
              useMenu:setPosition(ccp(size.width/2,80))
            end
            useMenu:setTouchPriority(-(layerNum-1)*20-2)
            dialogBg:addChild(useMenu)
        end
    end


    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local uBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    uBg:setTouchPriority(-(layerNum-1)*20-1)
    uBg:setContentSize(G_VisibleSize)
    uBg:setOpacity(0)
    uBg:setAnchorPoint(ccp(0.5,0))
    uBg:setPosition(ccp(G_SW/2,G_SH/2+size.height/2))
    self.dialogLayer:addChild(uBg,1)

    local dBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    dBg:setTouchPriority(-(layerNum-1)*20-1)
    dBg:setContentSize(G_VisibleSize)
    dBg:setOpacity(0)
    dBg:setAnchorPoint(ccp(0.5,1))
    dBg:setPosition(ccp(G_SW/2,G_SH/2-size.height/2))
    self.dialogLayer:addChild(dBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--购买数量：可滑动、可手动填写
function smallDialog:showBuyPropsDialogWithSlider(layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    local sd=smallDialog:new()
    local dialog=sd:initBuyPropsDialogWithSlider(layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    return sd
end
function smallDialog:initBuyPropsDialogWithSlider(layerNum,buyItem,costTb,callback,maxNum,useNum,btnStr)
    local size = CCSizeMake(550,500)
    self.isTouch=true
    self.isUseAmi=true

    self.type="buyPropsDialogWithSlider"

    self.itemCost = costTb
    self.itemCostLb = {}
    self.activityDiscountLb = nil

    if useNum and useNum > 0 then
      self.useNum=useNum
    else
      self.useNum=1
    end
    

    if costTb and SizeOfTable(costTb) > 1 then
      size.height = size.height + (SizeOfTable(costTb) - 1) * 40
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()


    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if buyItem and costTb then
        if maxNum and maxNum > 0 then
          self.maxNum=maxNum
        end
        local spY = size.height-110
        local sprite, spScale =G_getItemIcon(buyItem,100)
        if sprite then
            sprite:setAnchorPoint(ccp(0,0.5))
            sprite:setPosition(25,spY)
            dialogBg:addChild(sprite,2)
        end
        -- 可获得道具数量
        local numLb=GetTTFLabel("x"..FormatNumber(buyItem.num),20/spScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(ccp(sprite:getContentSize().width - 10,5))
        sprite:addChild(numLb,4)
        local nameLb=GetTTFLabelWrap(buyItem.name,G_t4,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0,0))
        nameLb:setPosition(ccp(140,spY+25))
        dialogBg:addChild(nameLb,1)
        if nameLb:getPositionY() +  nameLb:getContentSize().height > self.bgSize.height - 50 then
          nameLb:setPositionY(self.bgSize.height - 50 - nameLb:getContentSize().height)
        end
        
        local descLb=GetTTFLabelWrap(getlocal(buyItem.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(140,math.min(spY,nameLb:getPositionY() - 5)))
        dialogBg:addChild(descLb,1)

        local itemNum = GetTTFLabelWrap(getlocal("youhua_canBuyNum",{self.maxNum}),G_t5,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        itemNum:setAnchorPoint(ccp(0.5,1))
        itemNum:setPosition(75, spY - 60)
        dialogBg:addChild(itemNum)

        local startY = 80
        for k,v in pairs(costTb) do
          startY = startY + 40

          local cost = 9999999
          if type(v) == "string" then
            local typeAndId=Split(v,"_")
            local pType = typeAndId[1]
            local id = typeAndId[2]
            if pType == "alienStone" then
              cost = alienWeaponStoneVoApi:getShopItemTotalCost(id,self.useNum)
            end
          else
            cost = self.useNum * v
          end
          local costLb=GetTTFLabel(FormatNumber(cost),25)
          costLb:setAnchorPoint(ccp(0.5,0.5))
          costLb:setPosition(ccp(size.width/2,startY))
          dialogBg:addChild(costLb)
          self.itemCostLb[k] = costLb

          local picStr
          local iconSize = 33
          local isEnought = false
          if k == "gem" then
            if (playerVoApi:getGems() >= cost)then
              isEnought = true
            end
            picStr = "IconGold.png"
          elseif k == "qshy" then
            isEnought=true
            picStr = "qshy_p2.png"
          elseif k == "xsdh" then
            isEnought=true
            picStr = "acXsdh_item1.png"
        elseif k == "p6408" then
            isEnought=true
            picStr = "item_prop_6408.png"
        elseif k == "p6409" then
            isEnought=true
            picStr = "item_prop_6409.png"
        elseif k == "aump1" then
            isEnought=true
            picStr = "armyUniform_icon_p1.png"
        elseif k == "aump2" then
            isEnought=true
            picStr = "armyUniform_icon_p2.png"
        elseif k == "aump3" then
            isEnought=true
            picStr = "armyUniform_icon_p3.png"
        elseif k == "aump4" then
            isEnought=true
            picStr = "armyUniform_icon_p4.png"
        elseif k == "aump5" then
            isEnought=true
            picStr = "armyUniform_icon_p5.png"
        elseif k == "aump6" then
            isEnought=true
            picStr = "armyUniform_icon_p6.png"
        elseif k == "aump7" then
            isEnought=true
            picStr = "armyUniform_icon_p7.png"
        elseif k == "aump8" then
            isEnought=true
            picStr = "armyUniform_icon_p8.png"    
        else
            local typeAndId=Split(k,"_")
            if typeAndId and SizeOfTable(typeAndId) == 2 then
              local pType = typeAndId[1]
              local id = typeAndId[2]
              if pType == "accessoryI" then
                local shopProps = accessoryVoApi:getShopPropNum()
                if shopProps[id] >= cost then
                  isEnought = true
                end
                if(id=="p8")then
                  picStr="accessoryP8_1.png"
                elseif(id=="p9")then
                  picStr="accessoryP9_1.png"
                elseif id == "p10" then
                  picStr="accessoryP10_1.png"
                end
              elseif pType == "tender" and id == "exp" then
                if tenderVoApi:getExp() >= cost then
                  isEnought = true
                end
                picStr = "tender_exp_icon.png"
                iconSize = 45
              elseif pType == "alienStone" then
                local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(tonumber(id))
                if hasCoinNum >= cost then
                  isEnought = true
                end
                picStr = "alien_stone_prop_"..id..".png"
              elseif pType == "gpsj" then
                isEnought = true
                picStr = "acGpsj_icon_c"..id..".png"
              else
                local name,pic,desc,id2,index,eType,equipId,iconbg,mpic = getItem(id,pType,v)
                picStr = pic
                if pType == "u" then
                  if id == "r4" and playerVoApi:getR4() >= cost then
                    isEnought = true
                  elseif id == "gems" and playerVoApi:getGems() >= cost then
                    isEnought = true
                  elseif id == "r1" and playerVoApi:getR1() >= cost then
                    isEnought = true
                  elseif id == "r2" and playerVoApi:getR2() >= cost then
                    isEnought = true
                  elseif id == "r3" and playerVoApi:getR3() >= cost then
                    isEnought = true
                  end
                elseif pType == "p" then
                  if bagVoApi:getItemNumId(id2) >= cost then
                    isEnought = true
                  end
                end
              end
            end
        end
          if isEnought == false then
            costLb:setColor(G_ColorRed)
          else
            costLb:setColor(G_ColorWhite)
          end
          
          if picStr then
            local costIcon=CCSprite:createWithSpriteFrameName(picStr)
            costIcon:setAnchorPoint(ccp(1,0.5))
            costIcon:setPosition(ccp(-2,costLb:getContentSize().height/2))
            costLb:addChild(costIcon)
            costIcon:setScale(iconSize/costIcon:getContentSize().width)
          end

          if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and buyItem.type=="p" and buyItem.key=="p1")then
            local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(ccp(costLb:getPositionX()-15,costLb:getPositionY()))
            dialogBg:addChild(lineSp,2)
            lineSp:setColor(G_ColorRed)
            lineSp:setScaleX(1.4)

            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
            gemIcon:setPosition(ccp(costLb:getPositionX()+60,costLb:getPositionY()));
            dialogBg:addChild(gemIcon,2)

            local lbPrice=GetTTFLabel(v*acMedalVoApi:getAcVo().discount,25)
            lbPrice:setPosition(costLb:getPositionX()+80,costLb:getPositionY())
            lbPrice:setAnchorPoint(ccp(0,0.5));
            dialogBg:addChild(lbPrice,2)
            self.activityDiscountLb = lbPrice
          end

        end

        local height=startY + 85
        local areaBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        areaBg:setPosition(ccp(size.width/2,height))
        areaBg:setOpacity(180)
        areaBg:setContentSize(CCSize(size.width-4,120))
        dialogBg:addChild(areaBg)

        local function sliderTouch(handler,object)
            if newGuidMgr:isNewGuiding() == true then
                do
                  return
                end
            end
            
            local count = math.floor(object:getValue())
            self.useNum=count                
            if self.numLb then
              self.numLb:setString(self.useNum)
            end

            for k,v in pairs(self.itemCost) do
              local costLb = self.itemCostLb[k]
              if costLb then
                  local cost = 9999999
                  if type(v) == "string" then
                    local typeAndId=Split(v,"_")
                    local pType = typeAndId[1]
                    local id = typeAndId[2]
                    if pType == "alienStone" then
                      cost = alienWeaponStoneVoApi:getShopItemTotalCost(id,self.useNum)
                    end
                  else
                    cost = self.useNum * v
                  end
                  costLb:setString(FormatNumber(cost))
                  if(self.activityDiscountLb)then
                    self.activityDiscountLb:setString(math.floor(cost * acMedalVoApi:getAcVo().discount))
                  end
                  local isEnought = false
                  if k == "gem" then
                    if (playerVoApi:getGems() >= cost)then
                      isEnought = true
                    end
                  elseif k == "qshy" then
                    isEnought=true
                  elseif k == "xsdh" then
                    isEnought=true
                elseif k == "p6408" then
                    isEnought=true
                elseif k == "p6409" then
                    isEnought=true
                elseif k == "aump1" then
                    isEnought=true
                elseif k == "aump2" then
                    isEnought=true
                elseif k == "aump3" then
                    isEnought=true
                elseif k == "aump4" then
                    isEnought=true
                elseif k == "aump5" then
                    isEnought=true
                elseif k == "aump6" then
                    isEnought=true
                elseif k == "aump7" then
                    isEnought=true
                elseif k == "aump8" then
                    isEnought=true
                  else
                    local typeAndId=Split(k,"_")
                    if typeAndId and SizeOfTable(typeAndId) == 2 then
                      local pType = typeAndId[1]
                      local id = typeAndId[2]
                      if pType == "accessoryI" then
                        local shopProps = accessoryVoApi:getShopPropNum()
                        if shopProps[id] >= cost then
                          isEnought = true
                        end
                      elseif pType == "u" then
                        if id == "r4" and playerVoApi:getR4() >= cost then
                          isEnought = true
                        elseif id == "gems" and playerVoApi:getGems() >= cost then
                          isEnought = true
                        elseif id == "r1" and playerVoApi:getR1() >= cost then
                          isEnought = true
                        elseif id == "r2" and playerVoApi:getR2() >= cost then
                          isEnought = true
                        elseif id == "r3" and playerVoApi:getR3() >= cost then
                          isEnought = true
                        end
                      elseif pType == "p" then
                        id=tonumber(id) or tonumber(RemoveFirstChar(id))
                        if bagVoApi:getItemNumId(id) >= cost then
                          isEnought = true
                        end
                      elseif pType == "tender" then
                        if id == "exp" and tenderVoApi:getExp() >= cost then
                          isEnought = true
                        end
                      elseif pType == "gpsj" then
                        isEnought = true
                      elseif pType == "alienStone" then
                        local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(tonumber(id))
                        if hasCoinNum >= cost then
                          isEnought = true
                        end
                      end
                    end
                  end
                  if isEnought == false then
                    costLb:setColor(G_ColorRed)
                  else
                    costLb:setColor(G_ColorWhite)
                  end
              end
            end
        end
        local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
        local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
        local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setScale(0.8)
        slider:setTouchPriority(-(layerNum-1)*20-3)
        slider:setIsSallow(true)
        
        slider:setMinimumValue(1)
        
        slider:setMaximumValue(self.maxNum)
        
        slider:setValue(self.useNum)
        slider:setPosition(ccp(size.width/2+70,height))
        dialogBg:addChild(slider)


        local function resetSliderValue(valueNum)
          if valueNum and valueNum >= 0 then
            slider:setValue(valueNum)
          end
        end

        local function touchNumBg(object,name,tag)
            if self.maxNum then
              local numLen = string.len(self.maxNum)
              smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,layerNum+1,numLen,resetSliderValue,getlocal("youhua_buyNum"),getlocal("youhua_setPropNum"))
            end
        end

        local numBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(0.5,0.5))
        numBg:setTouchPriority(-(layerNum-1)*20-4)
        numBg:setPosition(80,height)
        dialogBg:addChild(numBg)
        
        self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
        self.numLb:setAnchorPoint(ccp(0.5,0.5))
        self.numLb:setPosition(ccp(80,height))
        dialogBg:addChild(self.numLb)
        
        local function touchAdd()
            if newGuidMgr:isNewGuiding() then --新手引导
                    do
                      return
                    end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            slider:setValue(slider:getValue()+1);
        end
        
        local function touchMinus()
            if newGuidMgr:isNewGuiding() then --新手引导
                    do
                      return
                    end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if slider:getValue()-1>0 then
                slider:setValue(slider:getValue()-1);
            end
        end
        
        local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
        addSp:setPosition(ccp(size.width-35,height))
        dialogBg:addChild(addSp)
        addSp:setTouchPriority(-(layerNum-1)*20-3)
        
        local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
        minusSp:setPosition(ccp(180,height))
        dialogBg:addChild(minusSp)
        minusSp:setTouchPriority(-(layerNum-1)*20-3)

    
        local function buyHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if callback then
                callback(self.useNum)
            end
            self:close()
        end
        local buyBtnSize=25
        if G_getCurChoseLanguage()=="ru" then
            buyBtnSize=22
        end
        btnStr=btnStr or getlocal("buy")
        local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,2,btnStr,buyBtnSize)
        local buyMenu=CCMenu:createWithItem(buyItem)
        buyMenu:setPosition(ccp(size.width/2,60))
        buyMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(buyMenu,1)
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

-- 道具购买提示弹板（没有滑动条，没有可购买数量，只有道具基本信息、花费资源的展示和购买按钮）
function smallDialog:showBuyPropsDialogWithoutSlider(layerNum,buyItem,costTb,callback,btnStr)
    local sd=smallDialog:new()
    local dialog=sd:initBuyPropsDialogWithoutSlider(layerNum,buyItem,costTb,callback,btnStr)
    return sd
end

function smallDialog:initBuyPropsDialogWithoutSlider(layerNum,buyItem,costTb,callback,btnStr)
    local size = CCSizeMake(550,400)
    self.isTouch=true
    self.isUseAmi=true
    
    if costTb and SizeOfTable(costTb) > 1 then
        size.height = size.height + (SizeOfTable(costTb) - 1) * 40
    end

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if buyItem and costTb then
        local spY = size.height-110
        local sprite, spScale =G_getItemIcon(buyItem,100)
        if sprite then
            sprite:setAnchorPoint(ccp(0,0.5))
            sprite:setPosition(25,spY)
            dialogBg:addChild(sprite,2)
        end

        -- 可获得道具数量
        local numLb=GetTTFLabel("x"..FormatNumber(buyItem.num),20/spScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(ccp(sprite:getContentSize().width - 10,5))
        sprite:addChild(numLb,4)

        local nameLb=GetTTFLabelWrap(buyItem.name,G_t4,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0,0))
        nameLb:setPosition(ccp(140,spY+25))
        dialogBg:addChild(nameLb,1)
        if nameLb:getPositionY() +  nameLb:getContentSize().height > self.bgSize.height - 50 then
          nameLb:setPositionY(self.bgSize.height - 50 - nameLb:getContentSize().height)
        end
        
        local descLb=GetTTFLabelWrap(getlocal(buyItem.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(140,math.min(spY,nameLb:getPositionY() - 5)))
        dialogBg:addChild(descLb,1)


        local startY = 80
        for k,v in pairs(costTb) do
            startY = startY + 40

            local cost = v
            local costLb=GetTTFLabel(FormatNumber(cost),25)
            costLb:setAnchorPoint(ccp(0.5,0.5))
            costLb:setPosition(ccp(size.width/2,startY))
            dialogBg:addChild(costLb)

            local picStr
            local iconSize = 33
            local isEnought = false
            if k == "gem" then
                if (playerVoApi:getGems() >= cost)then
                    isEnought = true
                end
                picStr = "IconGold.png"
            end
            if isEnought == false then
                costLb:setColor(G_ColorRed)
            else
                costLb:setColor(G_ColorWhite)
            end
          
            if picStr then
                local costIcon=CCSprite:createWithSpriteFrameName(picStr)
                costIcon:setAnchorPoint(ccp(1,0.5))
                costIcon:setPosition(ccp(-2,costLb:getContentSize().height/2))
                costLb:addChild(costIcon)
                costIcon:setScale(iconSize/costIcon:getContentSize().width)
            end
        end

        local height=startY + 85
    
        local function buyHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if callback then
                callback()
            end
            self:close()
        end
        local buyBtnSize=25
        if G_getCurChoseLanguage()=="ru" then
            buyBtnSize=22
        end
        btnStr=btnStr or getlocal("buy")
        local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,2,btnStr,buyBtnSize)
        local buyMenu=CCMenu:createWithItem(buyItem)
        buyMenu:setPosition(ccp(size.width/2,60))
        buyMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(buyMenu,1)
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--道具获取方式弹板(战术组件功能时添加)
function smallDialog:showItemGetTypeDialog(item,curNum,getList,layerNum,clickCallBack)
      local sd=smallDialog:new()
      local dialog=sd:initItemGetTypeDialog(item,curNum,getList,layerNum,clickCallBack)
      return sd
end
function smallDialog:initItemGetTypeDialog(item,curNum,getList,layerNum,clickCallBack)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")

    -- 引力失常的plist
    G_ap("boatImage/mainUi/activity/speedupDiscImage")
    local function touchHandler()
        
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    local size=CCSizeMake(600,660)
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
        G_rp("boatImage/mainUi/activity/speedupDiscImage")
        return self:close()
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    
    local quitItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",close,nil,getlocal("fight_close"),25)
    local quitBtn  = CCMenu:createWithItem(quitItem)
    quitBtn:setTouchPriority(-(layerNum-1)*20-6)
    quitBtn:setPosition(ccp(size.width*0.5,50))
    self.bgLayer:addChild(quitBtn)

    
    local titleLb = GetTTFLabel(getlocal("tactical_getWay"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width*0.5,size.height-23))
    self.bgLayer:addChild(titleLb)


    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    self.closeBtn = closeBtn

    -- 道具信息
    local iconSize = 100
    local icon = G_getItemIcon(item,iconSize,true,layerNum)
    icon:ignoreAnchorPointForPosition(false)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setPosition(ccp(100,self.bgSize.height-60))
    icon:setIsSallow(false)
    icon:setTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(icon,1)

    local propNameLb=GetTTFLabel(item.name,G_t4)
    propNameLb:setPosition(icon:getPositionX()+iconSize*0.5+10,icon:getPositionY()-10)
    propNameLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(propNameLb)

    local propNumLb = GetTTFLabel(getlocal("propOwned")..curNum,G_t5)
    propNumLb:setAnchorPoint(ccp(0,0))
    propNumLb:setPosition(ccp(propNameLb:getPositionX(),icon:getPositionY()-iconSize+10))
    self.bgLayer:addChild(propNumLb)

    local function touch( ... )
       
    end
    local temH = icon:getPositionY()-iconSize-110
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),touch)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setContentSize(CCSizeMake(size.width-4,temH))
    bgSp:setPosition(ccp(size.width/2,100))
    self.bgLayer:addChild(bgSp)

    local line = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(bgSp:getContentSize().width/2,temH - 50))
    bgSp:addChild(line)

    local getPropDescLb=GetTTFLabelWrap(getlocal("get_prop_channel_Desc"),G_t4,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    getPropDescLb:setPosition(bgSp:getContentSize().width/2,temH-40)
    getPropDescLb:setAnchorPoint(ccp(0.5,0));
    bgSp:addChild(getPropDescLb)

    local isMoved=false
    local cellWidth=self.bgLayer:getContentSize().width-40
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #getList
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,140)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local temHeight = 120
            local temLbHeight = 28
            local function cellClick( ... )
                
            end
            local isUnlock=-1--（1可跳转 -1 未开启 0 已开启，不用跳转）
            local getTypeDate = getList[idx+1]
            local gType = getTypeDate[1]
            local gIndex = getTypeDate[2]
            local titleStr = ""
            local subDescStr = ""
            if gType=="tactical" then
              titleStr = getlocal("tactical_get"..gIndex.."_title")
              subDescStr = getlocal("tactical_get"..gIndex.."_desc")
              isUnlock = 1
            elseif gType=="baseSkin" then
              if type(gIndex) == "number" then
                  titleStr = getlocal("baseSkin_get"..gIndex.."_title")
                  subDescStr = getlocal("baseSkin_get"..gIndex.."_desc")
                  isUnlock = 1
                  if tonumber(gIndex) == 2 then
                    isUnlock = 0
                  end
              else
                if gIndex == "pfzm" then--对应的产出活动名字，后续做活动时添加
                  titleStr = getlocal("activity_timelimit_open")
                  subDescStr = getlocal("activity_pfzm_title")
                  local pfzmVo = activityVoApi:getActivityVo(gIndex)
                  if pfzmVo ~= nil and activityVoApi:isStart(pfzmVo) == true then
                      isUnlock=1
                  end
                end
                if isUnlock == -1 then
                    --对应活动还没有，等做了这个活动再改成上面的逻辑
                    titleStr = getlocal("prop_followUpActivityOutput")
                    subDescStr = getlocal("alliance_notOpen")
                end
              end
            elseif gType=="overload" then
              if gIndex == "lottery" then
                titleStr = getlocal("plane2_get_lottery_title")
                subDescStr = getlocal("plane2_get_lottery_desc")
                isUnlock = 1

                -- 处理7，8号位的零件
                if item.eType == "f" then
                    local posIndex = tonumber(string.sub(item.key, 2, 2))
                    local posCfg = planeOverLoadVoApi:getPosCfgByIndex(posIndex)
                    if posCfg and posCfg.isShowGo == 0 then
                        titleStr = getlocal("prop_followUpActivityOutput")
                        subDescStr = getlocal("prop_followUpActivityOutput")
                        isUnlock = 0
                    end
                end

              end
            elseif gType=="armyUniform" then
                titleStr = getlocal("armyUniform_title")
                subDescStr = getlocal("armyUniformUp_getWay")
                isUnlock = armyUniformVoApi:checkOpen(false) and 1 or -1
            else
                titleStr = getlocal("prop_noOpen")
                subDescStr = getlocal("alliance_notOpen")
                isUnlock=-1        
            end
            local function clickBgHandler( ... )
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                if self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==true then
                    return
                end
                if isUnlock < 1 then
                    return
                end
                if clickCallBack then
                  clickCallBack(gType,gIndex)
                end
                self:close()
            end
            local sprieBg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(45, 28, 1, 1),clickBgHandler)
            sprieBg:setContentSize(CCSizeMake(cellWidth,temHeight-10))
            sprieBg:setAnchorPoint(ccp(0.5,1))
            sprieBg:setPosition(ccp(cellWidth/2,temHeight))
            sprieBg:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(sprieBg)

            local subTitleSp=CCSprite:createWithSpriteFrameName("newUI_task_time_bg.png")
            local function nilFunc()
            end
            local subTitleSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_sub_title_bg.png",CCRect(30, 22, 1, 1),nilFunc)
            subTitleSp:setContentSize(CCSizeMake(cellWidth-100,44))
            subTitleSp:setAnchorPoint(ccp(0,0.5))
            subTitleSp:setPosition(ccp(-2,sprieBg:getContentSize().height+3))
            cell:addChild(subTitleSp,2)
            
            
            local subTitleLb=GetTTFLabelWrap(titleStr,G_t5,CCSize(subTitleSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subTitleLb:setPosition(ccp(10,subTitleSp:getContentSize().height/2+2))
            subTitleLb:setAnchorPoint(ccp(0,0.5));
            subTitleSp:addChild(subTitleLb)

            
            local subDescLb=GetTTFLabelWrap(subDescStr,G_t5,CCSize(sprieBg:getContentSize().width-120, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subDescLb:setPosition(ccp(10,sprieBg:getContentSize().height-subTitleSp:getContentSize().height/2-10))
            subDescLb:setAnchorPoint(ccp(0,1));
            sprieBg:addChild(subDescLb)
            
            
            local addH = 0
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                addH = -20
            end
            if isUnlock==1 then
                local equipBtn=GetButtonItem("newUI_IconReturnBtn.png","newUI_IconReturnBtn_Down.png","newUI_IconReturnBtn_Down.png",clickBgHandler,11,nil,0)
                local equipMenu=CCMenu:createWithItem(equipBtn)
                equipMenu:setAnchorPoint(ccp(0.5,0.5))
                equipMenu:setPosition(ccp(sprieBg:getContentSize().width-50,sprieBg:getContentSize().height/2))
                equipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                sprieBg:addChild(equipMenu,1)
            elseif isUnlock == -1 then
                local unlockStr= "local_war_stage_1"
                local lockLb=GetTTFLabel(getlocal(unlockStr),G_t5)
                lockLb:setPosition(ccp(sprieBg:getContentSize().width-25,sprieBg:getContentSize().height/2+addH))
                lockLb:setAnchorPoint(ccp(1,0.5));
                sprieBg:addChild(lockLb)
                lockLb:setColor(G_notOwnedColor)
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
    
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,temH-70),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.refreshData.tableView:setAnchorPoint(ccp(0.5,0))
    self.refreshData.tableView:setPosition(ccp(20,bgSp:getPositionY()+10))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    self:addForbidSp(self.bgLayer,size,layerNum)

    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

--bgSrc:9宫格背景图片 size:对话框大小     tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 isRichLabel:是否使用变色label
function smallDialog:init_lhlj(bgSrc, size, istouch, isuseami, layerNum, textTab, textSize, textColorTab, title, isUseSize, isRichLabel, tabAlignment)
    if G_getCurChoseLanguage() == "ar" then
        isRichLabel = nil
    end
    self.isTouch = istouch
    self.isUseAmi = isuseami
    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_lhlj_info_bkg.png",CCRect(220, 100, 1, 1), touchHandler)
    dialogBg:setContentSize(size)
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    

    self.dialogLayer = CCLayer:create()
    self.bgLayer = dialogBg
    local bgLayerSize = CCSizeMake(500, 60)
    if isUseSize ~= nil and isUseSize == true then
        bgLayerSize = CCSizeMake(size.width, bgLayerSize.height)
    end
    self.bgSize = bgLayerSize

    -- 计算lable
    local sizeLb = 10

    local lbTb = {}
    for k, v in pairs(textTab) do
        local alignment = kCCTextAlignmentLeft
        if tabAlignment and type(tabAlignment) == "table" and tabAlignment[k] then
            alignment = tabAlignment[k]
        end

        local textWidth = 430
        if isUseSize ~= nil and isUseSize == true then
            textWidth = size.width - 40
        end
        local lable = nil
        local purStr = nil
        local sizeLable = nil
        if isRichLabel ~= nil then
            -- 返回label和纯字符串（计算label的height）
            lable, purStr = getRichLabel(v, textSize, CCSize(textWidth, 0))
            sizeLable = GetTTFLabelWrap(purStr, textSize, CCSize(textWidth, 0), alignment, kCCVerticalTextAlignmentTop)
        else
            lable = GetTTFLabelWrap(v, textSize, CCSize(textWidth, 0), alignment, kCCVerticalTextAlignmentTop)
            sizeLable = lable
        end

        lable:setColor(ccc3(37,57,64))

        lable:setAnchorPoint(ccp(0, 0))
        local lbH = sizeLb
        if isRichLabel ~= nil then
            lbH = sizeLb + sizeLable:getContentSize().height
            lable:setPosition(ccp(36, lbH))
        else
            lable:setPosition(ccp(36, sizeLb))
        end
        table.insert(lbTb, {lable, lbH})

        self.bgLayer:addChild(lable, 2)

        sizeLb = sizeLb + sizeLable:getContentSize().height
    end

    if sizeLb == 10 then
        -- 没有内容按传过来的参数
        bgLayerSize.width = size.width
        bgLayerSize.height = size.height
        self.bgLayer:setContentSize(size)
    else
        -- 自适应大小size
        bgLayerSize.height = math.max(bgLayerSize.height + sizeLb, 334)
        self.bgLayer:setContentSize(bgLayerSize)
    end

    for i=1,#lbTb do
        lbTb[i][1]:setPositionY(bgLayerSize.height - sizeLb + lbTb[i][2]-50)
    end

    local mw =bgLayerSize.width
    local mh = bgLayerSize.height

    G_addWrapLb(dialogBg,ccp(mw / 2,mh - 18),getlocal("playerInfo"),G_getLS(22,20),mw, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local closeFunc = function()
        self:close()
    end

    G_addSp(dialogBg,ccp(mw - 14,G_getH(dialogBg) - 6),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self:show()

    local function touchDialog()
        if self.isTouch ~= nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self:userHandler()

    return self.dialogLayer
end

--bgSrc:9宫格背景图片 size:对话框大小     tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 isRichLabel:是否使用变色label
function smallDialog:init_zjdmx(bgSrc, size, istouch, isuseami, layerNum, textTab, textSize, textColorTab, title, isUseSize, isRichLabel, tabAlignment)
    if G_getCurChoseLanguage() == "ar" then
        isRichLabel = nil
    end
    self.isTouch = istouch
    self.isUseAmi = isuseami
    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("zjdmx_panel_bkg2.png",CCRect(5, 5, 1, 1), touchHandler)
    dialogBg:setContentSize(size)
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)

    self.dialogLayer = CCLayer:create()
    self.bgLayer = dialogBg
    local bgLayerSize = CCSizeMake(554, 60)
    if isUseSize ~= nil and isUseSize == true then
        bgLayerSize = CCSizeMake(size.width, bgLayerSize.height)
    end
    self.bgSize = bgLayerSize

    -- 计算lable
    local sizeLb = 10

    local lbTb = {}
    for k, v in pairs(textTab) do
        local alignment = kCCTextAlignmentLeft
        if tabAlignment and type(tabAlignment) == "table" and tabAlignment[k] then
            alignment = tabAlignment[k]
        end

        local textWidth = 490
        if isUseSize ~= nil and isUseSize == true then
            textWidth = size.width - 40
        end
        local lable = nil
        local purStr = nil
        local sizeLable = nil
        if isRichLabel ~= nil then
            -- 返回label和纯字符串（计算label的height）
            lable, purStr = getRichLabel(v, textSize, CCSize(textWidth, 0))
            sizeLable = GetTTFLabelWrap(purStr, textSize, CCSize(textWidth, 0), alignment, kCCVerticalTextAlignmentTop)
        else
            lable = GetTTFLabelWrap(v, textSize, CCSize(textWidth, 0), alignment, kCCVerticalTextAlignmentTop)
            sizeLable = lable
        end

        lable:setColor(ccc3(37,57,64))

        lable:setAnchorPoint(ccp(0, 0))
        local lbH = sizeLb
        if isRichLabel ~= nil then
            lbH = sizeLb + sizeLable:getContentSize().height
            lable:setPosition(ccp(36, lbH))
        else
            lable:setPosition(ccp(36, sizeLb))
        end
        table.insert(lbTb, {lable, lbH})

        self.bgLayer:addChild(lable, 2)

        sizeLb = sizeLb + sizeLable:getContentSize().height
    end

    if sizeLb == 10 then
        -- 没有内容按传过来的参数
        bgLayerSize.width = size.width
        bgLayerSize.height = size.height
        self.bgLayer:setContentSize(size)
    else
        -- 自适应大小size
        bgLayerSize.height = math.max(bgLayerSize.height + sizeLb, 334)
        self.bgLayer:setContentSize(bgLayerSize)
    end

    G_addScale9Sp(dialogBg, ccp(G_getW(self.bgLayer)*0.5, G_getH(self.bgLayer)*0.5-10), "BlackAlphaBg.png", CCRect(5,5, 1, 1), CCSizeMake(520, G_getH(self.bgLayer)-100), { anchorCcp = ccp(0.5,0.5), opacity=60})

    for i=1,#lbTb do
        lbTb[i][1]:setPositionY(bgLayerSize.height - sizeLb + lbTb[i][2]-50)
    end

    local mw =bgLayerSize.width
    local mh = bgLayerSize.height

    local titleBg = G_addSp(dialogBg,ccp(mw / 2,G_getH(dialogBg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("playerInfo"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local closeFunc = function()
        self:close()
    end
    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self:show()

    local function touchDialog()
        if self.isTouch ~= nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self:userHandler()

    return self.dialogLayer
end

function smallDialog:showLhljSureAndCancle(params)
    local sd = smallDialog:new()
    sd:initLhljSureAndCancle(params)
    return sd
end

function smallDialog:initLhljSureAndCancle(params)
    local layerNum = params.layerNum
    local size = params.size or CCSizeMake(481, 363)
    local title = params.title or getlocal("dialog_title_prompt")
    local contertText = params.contertText or ""
    local okCallBack = params.okCallBack
    local cancelCallBack = params.cancelCallBack
    local closeCallBack = params.closeCallBack
    local okBtnText = params.okBtnText or getlocal("confirm")
    local cancelBtnText = params.cancelBtnText or getlocal("cancel")

    self.dialogLayer=CCLayer:create()
    local mw,mh = size.width,size.height

    -- local mask = G_addLayerColor(self.dialogLayer,ccp(0,0),{opacity = 120})
    -- mask:setTouchPriority(-(layerNum-1)*20-20)
    G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(0,0,0,0), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=120,layerNum=layerNum,touchNum=2, childNum=0})

    local bg = G_addSp(self.dialogLayer,ccp(G_SW / 2,G_SH - 366),"ac_lhlj_tips_bg.png",{anchorCcp = ccp(0.5,1)})

    local tlb = G_addWrapLb(bg,ccp(mw / 2,mh - 23),title,G_getLS(26, 22),G_getW(bg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local cblack = G_addScale9Sp(bg, ccp(mw / 2,mh - 61), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(412,177), { anchorCcp = ccp(0.5,1)})

    local closeFunc = function()
        if closeCallBack and type(closeCallBack) == "function" then
            closeCallBack()
        end
        self:close()
    end
    G_addSp(bg,ccp(mw - 10,mh - 8),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = layerNum ,anchorCcp=ccp(1,1)})

    local text = G_addWrapLb(cblack,getCenterPoint(cblack),contertText,G_getLS(18,16),356, {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local okFunc = function()
        if okCallBack and type(okCallBack) == "function" then
            okCallBack()
        end
        self:close()
    end
    local sx = 190 / 2 + 35 / 2
    local ok_btn = G_addSp(bg,ccp(mw / 2 - sx,41),"ac_lhlj_btn_blue.png",{callFun = okFunc,layerNum =layerNum,anchorCcp=ccp(0.5,0)})
    local ok_lb = G_addWrapLb(ok_btn,getCenterPoint(ok_btn),okBtnText,G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})


    local cancelFunc = function()
        if cancelCallBack and type(cancelCallBack) == "function" then
            cancelCallBack()
        end
        self:close()
    end 

    local cancel_btn = G_addSp(bg,ccp(mw / 2 + sx,41),"ac_lhlj_btn_green.png",{callFun = cancelFunc,layerNum =layerNum,anchorCcp=ccp(0.5,0)})
    local canael_lb = G_addWrapLb(cancel_btn,getCenterPoint(cancel_btn),cancelBtnText,G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    sceneGame:addChild(self.dialogLayer,layerNum)
end
