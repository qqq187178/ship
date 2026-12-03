smallDialog={}

function smallDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      dialogLayer,         --对话框层
      bgSize,
      isTouch,
      isUseAmi,
      refreshData={},			--需要刷新的数据
      message,
      isSizeAmi,
      -- showPowerChangeSd,
      dialogNameStr = nil, -- 窗口名称（2017版结算面板优化时添加，需要特殊化处理时用于判断）
      type=nil,
      isCloseing=false, -- 为true则停止一切回调方法进行界面刷新
    }
    setmetatable(nc,self)
    self.__index=self
--    print("base.all=",base.allShowedSmallDialog)
    base.allShowedSmallDialog=base.allShowedSmallDialog+1
    return nc
end

function smallDialog:showSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,contentFontSize,propId,closeFun,worldCup,isLeftInMiddle)
      local sd=smallDialog:new()
      sd:initSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,nil,contentFontSize,propId,closeFun,worldCup,isLeftInMiddle)
      return sd
end

function smallDialog:showSureAndCancle2(bgSrc,size,fullRect,inRect,callBack,title,content,content2,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,content2Color)
      local sd=smallDialog:new()
      sd:initSureAndCancle2(bgSrc,size,fullRect,inRect,callBack,title,content,content2,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,content2Color)
      return sd
end

function smallDialog:showSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,lbColor,callBackHandler,type,isShowClose)
      local sd=smallDialog:new()
      sd:initSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,lbColor,callBackHandler,type,isShowClose)
end

function smallDialog:showTableViewSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler,isAutoHeight,contentSize)
      local sd=smallDialog:new()
      sd:initTableViewSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler,isAutoHeight,contentSize)
end

function smallDialog:showTableViewSureWithColorTb(bgSrc,size,fullRect,inRect,title,contentTb,colorTb,isuseami,layerNum,callBackHandler)
  local sd=smallDialog:new()
  sd:initTableViewSureWithColorTb(bgSrc,size,fullRect,inRect,title,contentTb,colorTb,isuseami,layerNum,callBackHandler)
end

function smallDialog:showECRaidDialog(title,content,isuseami,layerNum,lbColor,callBackHandler,isOneByOne,params)
      local sd=smallDialog:new()
      sd:initECRaidDialog(title,content,isuseami,layerNum,lbColor,callBackHandler,isOneByOne,params)
end

function smallDialog:showNormal(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textTab,textSize,textColorTab)
      local sd=smallDialog:new()
      sd:init(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textTab,textSize,textColorTab)
end

-- flag是否统一提示
function smallDialog:showTipsDialog(bgSrc,size,fullRect,inRect,textContnt,textSize,bgPoint,flag,bottomStr,reward,params,layerNum,fixH)
  -- print(textContnt)
    if base.pauseTips == true then
      do return end
    end
    if reward and SizeOfTable(reward)>0 then
        require "luascript/script/game/scene/gamedialog/newTipSmallDialog"
        newTipSmallDialog:showNewTipsDialog(reward)
        do return end
    end
    if flag==nil then
        flag=false
    end
    if flag==true then
        table.insert(base.allShowTipStrTb,{textContnt,1})--1是两个tip提示之间间隔5秒
        do return end
    else
        local sd=smallDialog:new()
        textSize = 24
        sd:initTipsDialog(bgSrc,size,fullRect,CCRect(268, 35, 1, 1),textContnt,textSize,bgPoint,bottomStr,layerNum,fixH)
    end
end

function smallDialog:showGetRewardTipsDialog(awardTb,titleStr)
      local sd=smallDialog:new()
      sd:initGetRewardDialog(awardTb,titleStr)

end

function smallDialog:showTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,ifDaily,isLocalName)
      local sd=smallDialog:new()
      sd:initTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,ifDaily,isLocalName)
end

function smallDialog:showRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,ifDaily)
      local sd=smallDialog:new()
      sd:initRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textContnt,textSize,itemTab,textColorTab,ifDaily)
end

function smallDialog:showPlayerInfoSmallDialog(bgSrc,size,fullRect,inRect,leftStr,leftCallBack,rightStr,rightCallBack,title,content,isuseami,layerNum,type,itemTab,closeCallBack,protected,pic,str3,callBack3,str4,callBack4,rank,serverWarRank,startTime,targetName,theUid)
    local sd
    if type == 1 and base.armyUniformSwitch == 1 then -- 聊天信息界面 如果开军装 显示带军装新版的
        local params = {}
        params.pic = pic
        params.rank = rank
        params.content = content
        params.targetName = targetName
        params.serverWarRank = serverWarRank
        params.startTime = startTime
        params.leftStr = leftStr
        params.leftCallBack = leftCallBack
        params.rightStr = rightStr
        params.rightCallBack = rightCallBack
        params.str3 = str3
        params.callBack3 = callBack3
        params.str4 = str4
        params.callBack4 = callBack4
        sd = armyUniformVoApi:showUniformChatInfoSD(layerNum, sceneGame, theUid, params)
    else
        sd=smallDialog:new()
        sd:initPlayerInfoSmallDialog(bgSrc,size,fullRect,inRect,leftStr,leftCallBack,rightStr,rightCallBack,title,content,isuseami,layerNum,type,itemTab,closeCallBack,protected,pic,str3,callBack3,str4,callBack4,rank,serverWarRank,startTime,targetName,theUid)
	  end
    return sd
end

function smallDialog:showBattleResultDialog(bgSrc,size,fullRect,inRect,isVictory,callBack,isuseami,layerNum,award,resultStar,isFuben,battleType,initialData,demage,ptb)
    local sd=smallDialog:new()
    if base.powerGuide2017==1 then
        sd:initBattleResultDialogNew(bgSrc,size,fullRect,inRect,isVictory,callBack,isuseami,layerNum,award,resultStar,isFuben,battleType,initialData,demage,ptb)
    else
        sd:initBattleResultDialog(bgSrc,size,fullRect,inRect,isVictory,callBack,isuseami,layerNum,award,resultStar,isFuben,battleType,ptb)
    end
    return sd
end

function smallDialog:showEnemyComingDialog(bgSrc,size,fullRect,inRect,istouch,isuseami,title,layerNum,itemTab)
      local sd=smallDialog:new()
      sd:initEnemyComingDialog(bgSrc,size,fullRect,inRect,istouch,isuseami,title,layerNum,itemTab)
	  return sd
end

function smallDialog:showUpgradeFeedDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
      local sd=smallDialog:new()
      sd:initUpgradeFeedDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
	  return sd
end

--smallDialog:showCodeRewardDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,3)
function smallDialog:showCodeRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
      local sd=smallDialog:new()
      sd:initCodeRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
      return sd
end

function smallDialog:showSearchEquipDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isjunshijiangtan,isShowReward,isSureFun,bottomStr)

      local sd=smallDialog:new()
      sd:initSearchEquipDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isjunshijiangtan,isShowReward,isSureFun,bottomStr)
end

function smallDialog:showSearchDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette)
      local sd=smallDialog:new()
      sd:initSearchDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette)
end

--smallDialog:showBindingSureDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,bindingHandler) bindingHandler回调，1facebook 2自定义
function smallDialog:showBindingSureDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler,title)
      local sd=smallDialog:new()
      local dialog=sd:initBindingSureDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler,title)
      return sd
end

function smallDialog:showJoinAllianceDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,isShowReward,chatDialog)
      local sd=smallDialog:new()
      local dialog=sd:initJoinAllianceDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,isShowReward,chatDialog)
      return sd
end

function smallDialog:showUrgentTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,leftBtnStr,rightBtnStr,leftCallBack,rightCallBack,isShowClose,item)
      local sd=smallDialog:new()
      local dialog=sd:initUrgentTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,leftBtnStr,rightBtnStr,leftCallBack,rightCallBack,isShowClose,item)
      return sd
end

function smallDialog:showSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      local sd=smallDialog:new()
      local dialog=sd:initSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      return sd
end

function smallDialog:showServerWarRankDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,serverWarRank)
      local sd=smallDialog:new()
      local dialog=sd:initServerWarRankDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,serverWarRank)
      return sd
end

function smallDialog:showTeamSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      local sd=smallDialog:new()
      local dialog=sd:initTeamSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
      return sd
end

-- smallDialog:showTeamServerWarResultDialog("PanelHeaderPopup.png",CCSizeMake(550,520),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("serverwarteam_record"),nil)
function smallDialog:showTeamServerWarResultDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,data,callback)
      local sd=smallDialog:new()
      local dialog=sd:initTeamServerWarResultDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,data,callback)
      return sd
end

function smallDialog:showBattleFundsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,dType)
      local sd=smallDialog:new()
      local dialog=sd:initBattleFundsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,dType)
      return sd
end

function smallDialog:showActivateDefendersDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback)
      local sd=smallDialog:new()
      local dialog=sd:initActivateDefendersDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback)
      return sd
end

function smallDialog:showFormationDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,type,isShowTank,tankLayerParent)
      local sd=smallDialog:new()
      local dialog=sd:initFormationDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,type,isShowTank,tankLayerParent)
      return sd
end

function smallDialog:showInfo(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textSize,infoTab,cellSize)
      local sd=smallDialog:new()
      local dialog = sd:initInfo(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textSize,infoTab,cellSize)
      return dialog
end

-- 异星科技终极buff
-- techType: 当前所选船种(异星科技种类)
-- treeId: 一种船对应一个科技树
function smallDialog:showAlienTechBuffInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techType,treeId)
      local sd=smallDialog:new()
      local dialog=sd:initAlienTechBuffInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techType,treeId)
      return sd
end

function smallDialog:initAlienTechBuffInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techType,treeId)
    self.isTouch=true
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    -- 科技树配置
    local treeCfg=alienTechVoApi:getTreeCfg()
    -- 此树所有科技的配置
    local cfg=treeCfg[techType]
    -- 科技终极buffid
    local subTreeId = cfg.subtreeId[treeId]
    -- 终极buff的配置
    local subTreeCfg = alienTechCfg.subtree[subTreeId]
    if subTreeCfg==nil then
        print("科技子树配置为空")
        do return end
    end 
    
    local valueTab = subTreeCfg.attr

    -- 科技树的研发点数
    local treeTechPoint = 0
    for k,v in pairs(subTreeCfg.tech) do
        treeTechPoint = treeTechPoint + alienTechVoApi:getTechLevel(v)
    end
    -- 是否生效，等级
    local isEffect = false
    local level = 0
    -- 判断当前是几级buff
    for k,v in pairs(subTreeCfg.point) do
        if treeTechPoint>=v then
            level = k
            isEffect = true
        end
    end

    local lbSize=20
    local lbHeight=0
    local wSpace=20+30
    local hSpace=5

    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        lbSize=16
    end

    size.height= 700 
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    -- 计算高度
    local tempLbHeight=0
    -- 算高度
    for k,v in pairs(valueTab) do

        local tmpHeight = 100
        -- 效果
        local desc1=GetTTFLabelWrap(getlocal("effect"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        -- 效果的高度，效果可能有多个
        local effectHeight = 0
        for attrId,value in pairs(v) do  
            local descStr=getlocal("alien_tech_tree_buff_"..attrId,{value}) 
            local desc2=GetTTFLabelWrap(descStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)      
            effectHeight = effectHeight + desc2:getContentSize().height
        end
        -- 生效条件
        local desc3=GetTTFLabelWrap(getlocal("get_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local treeName = cfg.desc[treeId]
        treeName = (tonumber(treeName) or tonumber(RemoveFirstChar(treeName)))
        treeName = getlocal(tankCfg[treeName].name)
        local getConditionsStr=getlocal("alien_tech_tree_buff_condition",{treeName,subTreeCfg.point[k]})
        local desc4=GetTTFLabelWrap(getConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        
        -- 作用范围
        local desc5 = GetTTFLabelWrap(getlocal("alien_tech_effect_range_title"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        local rangeStr
        if k==1 then
            rangeStr = getlocal("alien_tech_effect_range_1",{treeName})
        else
            rangeStr = getlocal("alien_tech_effect_range_2",{getlocal("alien_tech_class_name_"..cfg.troopType)})
        end
        local desc6 = GetTTFLabelWrap(rangeStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        -- 总高度
        tempLbHeight=tempLbHeight+tmpHeight+desc1:getContentSize().height+effectHeight+desc3:getContentSize().height+desc4:getContentSize().height+desc5:getContentSize().height+desc6:getContentSize().height+hSpace*7+10   
    end
    -- 需要刷新的数据
    self.refreshData={}
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize = size
            tmpSize.height = tempLbHeight
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            -- 初始化label 来真的了
            for k,v in pairs(valueTab) do
                
                local lbPosY=tempLbHeight-lbHeight-20

                -- 异星科技id
                local tankId=cfg.desc[treeId]
                tankId=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))

                local spSize=70
                local iconSp = CCSprite:createWithSpriteFrameName(tankCfg[tankId].icon)
                local scale=spSize/iconSp:getContentSize().width
                iconSp:setAnchorPoint(ccp(0.5,1))
                iconSp:setPosition(ccp(spSize/2+wSpace,lbPosY))
                iconSp:setScale(scale)
                cell:addChild(iconSp,1)

                local signPicName = "alien_tech_buff_icon_"..k..".png"
                if subTreeCfg.icon[k] then
                    signPicName = subTreeCfg.icon[k]
                end
                -- 角标
                local sighSp = CCSprite:createWithSpriteFrameName(signPicName)
                sighSp:setAnchorPoint(ccp(0,1))
                sighSp:setPosition(ccp(7,iconSp:getContentSize().height-9))
                iconSp:addChild(sighSp,1)

                local lbSize2 = lbSize+4
                if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                    lbSize2=lbSize
                end
                -- 科技名称和等级
                local nameStr=getlocal(subTreeCfg.buffName[k])
                local nameLb=GetTTFLabelWrap(nameStr,lbSize2,CCSize(size.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width*scale/2+6,iconSp:getPositionY()))
                nameLb:setColor(G_ColorGreen)
                cell:addChild(nameLb,1)

                -- 是否生效
                local effectStr=""
                local color
                if level>=k then
                    effectStr=getlocal("into_effect")
                    color=G_ColorGreenNew
                else
                    effectStr=getlocal("not_effect")
                    color=G_ColorRed
                end
                local effectLb=GetTTFLabelWrap(effectStr,lbSize+4,CCSize(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                effectLb:setAnchorPoint(ccp(0,0))
                effectLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width*scale/2+6,iconSp:getPositionY()-iconSp:getContentSize().height*scale))
                cell:addChild(effectLb,1)
                if color then
                    effectLb:setColor(color)
                end

                local tmpHeight = spSize + 5

                local desc1=GetTTFLabelWrap(getlocal("effect"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc1:setAnchorPoint(ccp(0,1))
                desc1:setPosition(ccp(wSpace,lbPosY-tmpHeight-hSpace))
                cell:addChild(desc1,1)
                -- 效果的高度，效果可能有多个
                local effectHeight = 0
                for attrId,value in pairs(v) do 
                    local descStr=getlocal("alien_tech_tree_buff_"..attrId).."+"
                    if value<1 then -- 百分比加成
                        descStr = descStr..(value*100).."%"
                    else
                        descStr = descStr..value.."%"
                    end
                    local desc2=GetTTFLabelWrap(descStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    desc2:setAnchorPoint(ccp(0,1))
                    desc2:setPosition(ccp(wSpace+30,lbPosY-tmpHeight-desc1:getContentSize().height-effectHeight-hSpace*2))
                    cell:addChild(desc2,1)
                    desc2:setColor(G_ColorYellowPro)
                    effectHeight = effectHeight + desc2:getContentSize().height
                end
                
                -- 生效条件
                local desc3=GetTTFLabelWrap(getlocal("get_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc3:setAnchorPoint(ccp(0,1))
                desc3:setPosition(ccp(wSpace,lbPosY-tmpHeight-desc1:getContentSize().height-effectHeight-hSpace*3))
                cell:addChild(desc3,1)
                local treeName = cfg.desc[treeId]
                treeName = (tonumber(treeName) or tonumber(RemoveFirstChar(treeName)))
                treeName = getlocal(tankCfg[treeName].name)
                local getConditionsStr=getlocal("alien_tech_tree_buff_condition",{treeName,subTreeCfg.point[k]})
                local desc4=GetTTFLabelWrap(getConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc4:setAnchorPoint(ccp(0,1))
                desc4:setPosition(ccp(wSpace+30,lbPosY-tmpHeight-desc1:getContentSize().height-effectHeight-desc3:getContentSize().height-hSpace*4))
                cell:addChild(desc4,1)
                -- 变色 达到黄色，未达到红色
                if level>=k then
                    desc4:setColor(G_ColorYellowPro)
                else
                    desc4:setColor(G_ColorRed)
                end

                -- 作用范围
                local desc5 = GetTTFLabelWrap(getlocal("alien_tech_effect_range_title"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc5:setAnchorPoint(ccp(0,1))
                desc5:setPosition(ccp(wSpace,lbPosY-tmpHeight-desc1:getContentSize().height-effectHeight-desc3:getContentSize().height-desc4:getContentSize().height-hSpace*5))
                cell:addChild(desc5,1)
                local rangeStr
                if k==1 then
                    rangeStr = getlocal("alien_tech_effect_range_1",{treeName})
                else
                    rangeStr = getlocal("alien_tech_effect_range_2",{getlocal("alien_tech_class_name_"..cfg.troopType)})
                end
                local desc6 = GetTTFLabelWrap(rangeStr,lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc6:setAnchorPoint(ccp(0,1))
                desc6:setPosition(ccp(wSpace+30,lbPosY-tmpHeight-desc1:getContentSize().height-effectHeight-desc3:getContentSize().height-desc4:getContentSize().height-desc5:getContentSize().height-hSpace*6))
                desc6:setColor(G_ColorYellowPro)
                cell:addChild(desc6,1)

                if k<SizeOfTable(valueTab) then
                    local lineSP = CCSprite:createWithSpriteFrameName("battle_result_line.png")
                    lineSP:setAnchorPoint(ccp(0.5,0.5))
                    lineSP:setScaleX((size.width-50)/lineSP:getContentSize().width)
                    lineSP:setScaleY(10/lineSP:getContentSize().height)
                    lineSP:setPosition(ccp(size.width/2,desc6:getPositionY()-desc6:getContentSize().height-25))
                    cell:addChild(lineSP,1)
                end

                lbHeight=lbHeight+tmpHeight+desc1:getContentSize().height+effectHeight+desc3:getContentSize().height+desc4:getContentSize().height+desc5:getContentSize().height+desc6:getContentSize().height+hSpace*7
                lbHeight = lbHeight + 50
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-10,self.bgSize.height-50),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setAnchorPoint(ccp(0,0))
    self.refreshData.tableView:setPosition(ccp(5,25))
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.refreshData.tableView,2)
    
    self:show()
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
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

function smallDialog:showAlienTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,techId,tid)
      local sd=smallDialog:new()
      local dialog=sd:initAlienTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,techId,tid)
      return sd
end

function smallDialog:showAlienTechSkillDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,tankId,index)
      local sd=smallDialog:new()
      local dialog=sd:initAlienTechSkillDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,tankId,index)
      return sd
end

function smallDialog:showAlienTechUnlockSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,type,tankId)
      local sd=smallDialog:new()
      local dialog=sd:initAlienTechUnlockSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,type,tankId)
      return sd
end

function smallDialog:showAlienTechSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techId)
      local sd=smallDialog:new()
      local dialog=sd:initAlienTechSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techId)
      return sd
end
function smallDialog:initAlienTechSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,techId)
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


    local bgWidth=self.bgSize.width
    local bgHeight=self.bgSize.height

    local titleLb=GetTTFLabel(getlocal("world_scene_info"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgWidth/2,bgHeight-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)



    if techId and techId~=0 then
        local tCfg=alienTechCfg.talent[techId]
        if tCfg~=nil then
            local iconStr=tCfg[alienTechCfg.keyCfg.icon][1]
            local subIconStr=tCfg[alienTechCfg.keyCfg.icon][2]
            local addAttrTb=tCfg[alienTechCfg.keyCfg.value]
            local level=alienTechVoApi:getTechLevel(techId)

            local spaceX=20
            local SpHeight=60
            local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png");
            --bgSp:setAnchorPoint(ccp(0,0))
            bgSp:setPosition(ccp(bgWidth/2+20,bgHeight-150))
            bgSp:setScaleX(bgWidth/bgSp:getContentSize().width)
            bgSp:setScaleY(SpHeight/bgSp:getContentSize().height)
            dialogBg:addChild(bgSp)

            local name=alienTechVoApi:getTechName(techId).." "..getlocal("fightLevel",{level})
            -- name="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local nameLb=GetTTFLabelWrap(name,25,CCSize(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(ccp(bgWidth/2,bgHeight-150))
            dialogBg:addChild(nameLb,2)

            local iSize=100
            local posY=bgHeight-270
            local icon=CCSprite:createWithSpriteFrameName(iconStr)
            icon:setScale(iSize/icon:getContentSize().width)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(spaceX+iSize/2,posY))
            dialogBg:addChild(icon)
            if subIconStr and subIconStr~="" then
                local subIcon=CCSprite:createWithSpriteFrameName(subIconStr)
                subIcon:setPosition(ccp(subIcon:getContentSize().width/2+10,icon:getContentSize().height-subIcon:getContentSize().height/2-10))
                icon:addChild(subIcon,1)
            end


            local curAddTb
            if level==0 then
                curAddTb=addAttrTb[1]
            else
                curAddTb=addAttrTb[level]
            end
            if curAddTb and SizeOfTable(curAddTb)>0 then
                local desc=""--alienTechVoApi:getTechDesc(techId)
                for k,v in pairs(curAddTb) do
                    local addAttrStr,skillType=alienTechVoApi:getAddAttrStr(k)
                    if skillType==1 then
                        desc=desc..addAttrStr.."+1,"
                    else
                        local addStr="+"..v..","
                        if k and tonumber(k) then
                            local sType=tonumber(k)
                            if sType==102 or sType==103 or sType==104 or sType==105 or sType==110 or sType==111 then
                                addStr="+"..v.."%,"
                            end
                        end
                        desc=desc..addAttrStr..addStr
                    end
                end
                if desc~="" then
                    desc=string.sub(desc,1,-2)
                end
                -- desc="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local descLb=GetTTFLabelWrap(desc,25,CCSize(bgWidth-iSize-spaceX-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                descLb:setAnchorPoint(ccp(0,0.5))
                descLb:setPosition(ccp(spaceX+iSize+10,posY))
                dialogBg:addChild(descLb,1)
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
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("confirm"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60+10))
    sureMenu:setTouchPriority(-(layerNum-1)*20-5);
    dialogBg:addChild(sureMenu)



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

function smallDialog:initAlienTechUnlockSlotDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,type,tankId)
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


    local bgWidth=self.bgSize.width
    local bgHeight=self.bgSize.height

    local titleLb=GetTTFLabel(getlocal("alien_tech_unlock_slot"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgWidth/2,bgHeight-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)



    local iconSize=80
    local iconBg=CCSprite:createWithSpriteFrameName("Icon_BG.png")
    local lockSp=CCSprite:createWithSpriteFrameName("alienTechLock.png")
    lockSp:setPosition(getCenterPoint(iconBg))
    iconBg:addChild(lockSp,1)
    iconBg:setScale(iconSize/iconBg:getContentSize().width)
    -- iconBg:setPosition(ccp(iconSize/2+30,bgHeight-180+10))
    -- dialogBg:addChild(iconBg,2)

    -- local techBgSp=CCSprite:createWithSpriteFrameName("alienTechBg1.png")
    -- techBgSp:setPosition(ccp(iconSize/2+35,bgHeight-180+10))
    iconBg:setPosition(ccp(iconSize/2+35,bgHeight-180+10))
    -- techBgSp:addChild(iconBg,1)
    dialogBg:addChild(iconBg,1)


    local nameStr=getlocal("alien_tech_slot")
    -- nameStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local nameLb=GetTTFLabelWrap(nameStr,30,CCSize(bgWidth-iconSize-70-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(ccp(iconSize+60,bgHeight-180+35+10))
    dialogBg:addChild(nameLb,2)
    nameLb:setColor(G_ColorYellowPro)

    local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
    local typeStr=getlocal("alien_tech_type",{getlocal(tankCfg[tid].name)})
    -- typeStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local typeLb=GetTTFLabelWrap(typeStr,25,CCSize(bgWidth-iconSize-70-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    typeLb:setAnchorPoint(ccp(0,0.5))
    typeLb:setPosition(ccp(iconSize+60,bgHeight-180-35+10))
    dialogBg:addChild(typeLb,2)



    local spBgWidth=bgWidth-40
    local spBgHeight=260
    local function touch()
    end
    local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
    bgSprie:setContentSize(CCSizeMake(spBgWidth,spBgHeight))
    bgSprie:setPosition(ccp(bgWidth/2,spBgHeight/2+115+20))
    bgSprie:setIsSallow(false)
    bgSprie:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(bgSprie,1)

    local isCanUnlock=false
    local slotTb=alienTechVoApi:getSlotByTank(tankId)
    local lockNum=0
    for k,v in pairs(slotTb) do
        if v and v==-1 then
            lockNum=lockNum+1
        end
    end
    local id=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
    local slotCost=tankCfg[id].slotCost
    local costCfgNum=SizeOfTable(slotCost)
    local unlockIndex
    local itemTb
    if costCfgNum>0 and costCfgNum>=lockNum then
        unlockIndex=costCfgNum-lockNum+1
        if slotCost[unlockIndex] then
            isCanUnlock=true
            itemTb=FormatItem(slotCost[unlockIndex])
            local itemNum=SizeOfTable(itemTb)
            for k,v in pairs(itemTb) do
                local iSize=100
                local icon,iiScale=G_getItemIcon(v,iSize,true,layerNum)
                icon:setTouchPriority(-(layerNum-1)*20-3)
                local px,py=spBgWidth/2-(itemNum-1)*120/2+(k-1)*120,iSize/2+20
                icon:setPosition(ccp(px,py))
                bgSprie:addChild(icon)

                local num=v.num
                local numLb=GetTTFLabel("x"..FormatNumber(num),20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getContentSize().width-10,5))
                icon:addChild(numLb,1)
                numLb:setScale(1/iiScale)
                local color=G_ColorWhite

                if v.type=="u" then
                    local pKey
                    if v.key=="gem" then
                        pKey="gems"
                    else
                        pKey=v.key
                    end
                    if playerVo[pKey] and playerVo[pKey]<num then
                        isCanUnlock=false
                        color=G_ColorRed
                    end
                elseif v.type=="p" then
                    local proid=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                    local pNum=bagVoApi:getItemNumId(proid)
                    if pNum and pNum<num then
                        isCanUnlock=false
                        color=G_ColorRed
                    end
                elseif v.type=="o" then
                    local tid=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                    local tNum=tankVoApi:getTankCountByItemId(tid)
                    if tNum and tNum<num then
                        isCanUnlock=false
                        color=G_ColorRed
                    end
                elseif v.type=="r" then
                    local rNum=alienTechVoApi:getAlienResByType(v.key)
                    if rNum and rNum<num then
                        isCanUnlock=false
                        color=G_ColorRed
                    end
                end
                numLb:setColor(color)
            end
        end
    end

    local checkOutStr=getlocal("alien_tech_check_out")
    -- checkOutStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local checkOutLb=GetTTFLabelWrap(checkOutStr,25,CCSize(spBgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    checkOutLb:setAnchorPoint(ccp(0.5,0.5))
    checkOutLb:setPosition(ccp(spBgWidth/2,spBgHeight-40))
    bgSprie:addChild(checkOutLb,2)
    checkOutLb:setColor(G_ColorYellowPro)

    local unlockStr=""
    if isCanUnlock==true then
        unlockStr=getlocal("alien_tech_slot_can_unlock")
    else
        unlockStr=getlocal("alien_tech_unlock_res_not_enough")
    end
    -- unlockStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local unlockLb=GetTTFLabelWrap(unlockStr,25,CCSize(spBgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    unlockLb:setAnchorPoint(ccp(0.5,0.5))
    unlockLb:setPosition(ccp(spBgWidth/2,spBgHeight-100))
    bgSprie:addChild(unlockLb,2)
    if isCanUnlock==true then
        unlockLb:setColor(G_ColorYellowPro)
    else
        unlockLb:setColor(G_ColorRed)
    end


    --解锁
    local function unlockHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function unlockCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if self.unlockAlienTechSlotBtn then
                    self.unlockAlienTechSlotBtn:setEnabled(false)
                end

                alienTechVoApi:setTechData(sData.data.alien)

                if itemTb and SizeOfTable(itemTb)>0 then
                    for k,v in pairs(itemTb) do
                        local num=v.num
                        if v.type=="u" then
                            local pKey
                            if v.key=="gem" then
                                pKey="gems"
                            else
                                pKey=v.key
                            end
                            if playerVo[pKey] then
                                playerVo[pKey]=playerVo[pKey]-num
                                if playerVo[pKey]<0 then
                                    playerVo[pKey]=0
                                end
                            end
                        elseif v.type=="p" then
                            local id=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                            bagVoApi:useItemNumId(id,num)
                        end
                    end
                end

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_unlock_slot_success"),30)
            end

            if callback then
                callback()
            end

            self:close()
        end
        local solt=unlockSlotIndex
        socketHelper:alienOpensolt(tankId,solt,unlockCallback)
    end
    local unlockItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn_Down.png",unlockHandler,2,getlocal("alien_tech_unlock"),25)
    local unlockMenu=CCMenu:createWithItem(unlockItem);
    unlockMenu:setPosition(ccp(size.width/2,60+10))
    unlockMenu:setTouchPriority(-(layerNum-1)*20-5);
    dialogBg:addChild(unlockMenu)
    if isCanUnlock==false then
        unlockItem:setEnabled(false)
    end
    self.unlockAlienTechSlotBtn=unlockItem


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

function smallDialog:initAlienTechSkillDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,tankId,index)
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


    local bgWidth=self.bgSize.width
    local bgHeight=self.bgSize.height


    local techTb=alienTechVoApi:getCanUseTechTbByTank(tType,tankId)


    local titleLb=GetTTFLabel(getlocal("alien_tech_wear"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgWidth/2,bgHeight-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)


    self.refreshData={}
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local num=SizeOfTable(techTb)
            return num
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth=self.bgSize.width-40
            local cellHeight=180
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellWidth=self.bgSize.width-40
            local cellHeight=180

            local tachData=techTb[idx+1]
            if tachData==nil or SizeOfTable(tachData)==0 or tachData.tid==nil then
                do return cell end
            end
            local techId=tachData.tid
            local sameTypeTechId=tachData.techId
            if techId and techId~=0 then
            else
                do return cell end
            end
            local status=tachData.status or 3

            local tCfg=alienTechCfg.talent[techId]
            if tCfg==nil then
                do return cell end
            end
            local iconStr=tCfg[alienTechCfg.keyCfg.icon][1]
            local subIconStr=tCfg[alienTechCfg.keyCfg.icon][2]
            local addAttrTb=tCfg[alienTechCfg.keyCfg.value]
            local level=alienTechVoApi:getTechLevel(techId)


            local spaceX=10
            local bgHeight=60
            local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png");
            --bgSp:setAnchorPoint(ccp(0,0))
            bgSp:setPosition(ccp(cellWidth/2+20,cellHeight-30))
            bgSp:setScaleX(cellWidth/bgSp:getContentSize().width)
            bgSp:setScaleY(bgHeight/bgSp:getContentSize().height)
            cell:addChild(bgSp)

            local name=alienTechVoApi:getTechName(techId).." "..getlocal("fightLevel",{level})
            -- name="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local nameLb=GetTTFLabelWrap(name,25,CCSize(cellWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0.5,0.5))
            nameLb:setPosition(ccp(cellWidth/2,cellHeight-30))
            cell:addChild(nameLb,2)


            local iSize=100
            local posY=(cellHeight-bgHeight)/2
            local icon=CCSprite:createWithSpriteFrameName(iconStr)
            icon:setScale(iSize/icon:getContentSize().width)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(spaceX+iSize/2,posY))
            cell:addChild(icon)
            if subIconStr and subIconStr~="" then
                local subIcon=CCSprite:createWithSpriteFrameName(subIconStr)
                subIcon:setPosition(ccp(subIcon:getContentSize().width/2+10,icon:getContentSize().height-subIcon:getContentSize().height/2-10))
                icon:addChild(subIcon,1)
            end

            local curAddTb
            if level==0 then
                curAddTb=addAttrTb[1]
            else
                curAddTb=addAttrTb[level]
            end
            local numSize=20
            if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="tw" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" then
                numSize =25
            end

            if curAddTb and type(curAddTb)=="table" and SizeOfTable(curAddTb)>0 then
                local desc=""
                for k,v in pairs(curAddTb) do
                    local addAttrStr,skillType=alienTechVoApi:getAddAttrStr(k)
                    if skillType==1 then
                        desc=desc..addAttrStr.."+1,"
                    else
                        local addStr="+"..v..","
                        if k and tonumber(k) then
                            local sType=tonumber(k)
                            if sType==102 or sType==103 or sType==104 or sType==105 or sType==110 or sType==111 then
                                addStr="+"..v.."%,"
                            end
                        end
                        desc=desc..addAttrStr..addStr.."\n"
                    end
                end
                if desc~="" then
                    desc=string.sub(desc,1,-2)
                end
                -- desc="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local descLb=GetTTFLabelWrap(desc,numSize,CCSize(cellWidth-iSize-spaceX-10-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                descLb:setAnchorPoint(ccp(0,0.5))
                descLb:setPosition(ccp(spaceX+iSize+10,posY))
                cell:addChild(descLb,1)
            end

            local posX=444
            if (status==0 or status==2) and level>0 then
                local function wearHandler()
                    if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        
                        local function alienUseCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                alienTechVoApi:setTechData(sData.data.alien)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_use_success"),30)

                                if callback then
                                    callback()
                                end

                                self:close()
                            end
                        end
                        if index and index<=4 then
                            local uIdx=0
                            local usedAlienTech=alienTechVoApi:getUsedAlienTech()
                            if usedAlienTech and usedAlienTech[tankId] and SizeOfTable(usedAlienTech[tankId])>0 then
                                local usedTb=usedAlienTech[tankId]
                                for k,v in pairs(usedTb) do
                                    if v and k<=index+uIdx then
                                        if type(v)=="string" then
                                            local talentType=alienTechCfg.talent[v][alienTechCfg.keyCfg.talentType]
                                            if talentType==2 then
                                                uIdx=uIdx+1
                                            end
                                        end
                                    end
                                end
                            end
                            local pos=index+uIdx
                            socketHelper:alienUse(techId,tankId,pos,alienUseCallback)
                        end
                    end
                end
                local wearItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",wearHandler,2,getlocal("alien_tech_wear"),25)
                wearItem:setScale(0.7)
                local wearMenu=CCMenu:createWithItem(wearItem)
                wearMenu:setPosition(ccp(posX,posY))
                wearMenu:setTouchPriority(-(layerNum-1)*20-2)
                cell:addChild(wearMenu)
            else
                local statusStr=getlocal("alien_tech_used_status_"..status)
                if level==0 then
                    statusStr=getlocal("alien_tech_used_status_3")
                end
                local statusLb=GetTTFLabelWrap(statusStr,25,CCSize(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                statusLb:setAnchorPoint(ccp(0.5,0.5))
                statusLb:setPosition(ccp(posX,posY))
                cell:addChild(statusLb,1)
                if status==3 or level==0 then
                    statusLb:setColor(G_ColorRed)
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgSize.height-115),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(20,20))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    self:addForbidSp(self.bgLayer,size,layerNum)
    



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

function smallDialog:initAlienTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callback,tType,techId,tid)
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()

    local tCfg=alienTechCfg.talent[techId]
    local icon=tCfg[alienTechCfg.keyCfg.icon][1]
    local subIcon=tCfg[alienTechCfg.keyCfg.icon][2]
    local talentType=tCfg[alienTechCfg.keyCfg.talentType]
    -- 前置科技模块需要的等级 table
    local enableRequireLv=tCfg[alienTechCfg.keyCfg.enableRequireLv]
    -- 需要前置科技子树的开发点数 number
    local enableRequireSubTreeLv = tCfg[alienTechCfg.keyCfg.unlockTreePoint] 
    -- 需要玩家的等级
    local enableRequirePlayerLv = tCfg[alienTechCfg.keyCfg.unlockPlayerLevel] 
    local name=alienTechVoApi:getTechName(techId)
    local desc,needPoint=alienTechVoApi:getTechDesc(techId)
    local hasTotalPoint=alienTechVoApi:getPointByType(tType)
    local isUnlock=alienTechVoApi:getTechIsUnlock(techId,tType)
    local effectTroops=G_clone(tCfg[alienTechCfg.keyCfg.effectTroops])
    if effectTroops and type(effectTroops)=="string" and effectTroops~="" then
        effectTroops={effectTroops}
    end 
    local isShowGai,tankGaiId=alienTechVoApi:getIsShowTankGaiBySid(techId)
    if isShowGai==true and tankGaiId then
        table.insert(effectTroops,tankGaiId)
    end
    local resourceConsume=tCfg[alienTechCfg.keyCfg.resourceConsume]
    local maxLv=tCfg[alienTechCfg.keyCfg.maxLv]
    local addAttrTb=G_clone(tCfg[alienTechCfg.keyCfg.value])
    if addAttrTb and addAttrTb[1] and addAttrTb[1]==0 then
        addAttrTb={}
    end
    local bgWidth=size.width
    local cellHeight=0
    local function getCellHeight()
        if cellHeight==0 then
            cellHeight=200
            -- if effectTroops and SizeOfTable(effectTroops)>0 then
            --     cellHeight=cellHeight+200
            -- end
            local curLevel=alienTechVoApi:getTechLevel(techId) or 0
            local maxLevel=maxLv
            if curLevel<maxLevel then
                local attrNum=SizeOfTable(addAttrTb[curLevel+1] or {})
                local costTb=resourceConsume[curLevel+1] or 0
                local itemTb=FormatItem(costTb)
                if itemTb and SizeOfTable(itemTb)>0 then
                    cellHeight=cellHeight+attrNum*80+200
                end
            else
                local attrNum=SizeOfTable(addAttrTb[maxLevel] or {})
                cellHeight=cellHeight+attrNum*80
            end
            if talentType and talentType==3 then
                -- local tankId=effectTroops[1]
                -- local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                -- local unlockDescLb=GetTTFLabelWrap(getlocal("alien_tech_unlock_tank_upgrade",{getlocal(tankCfg[tid].name)}),25,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                -- cellHeight=cellHeight+unlockDescLb:getContentSize().height+20
                for k,v in pairs(effectTroops) do
                    local tankId=v
                    local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                    local unlockDescLb=GetTTFLabelWrap(getlocal("alien_tech_unlock_tank_upgrade",{getlocal(tankCfg[tid].name)}),G_t6,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    cellHeight=cellHeight+unlockDescLb:getContentSize().height+10
                end
            end
            if curLevel<maxLevel then
                -- 所需的前置科技等级
                if enableRequireLv and SizeOfTable(enableRequireLv)>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_front_tech"),G_t4,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    local rHeight=lb1:getContentSize().height+5
                    for k,v in pairs(enableRequireLv) do
                        local lb=GetTTFLabelWrap(getlocal("alien_tech_level_tech",{alienTechVoApi:getTechName(k),v}),G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        rHeight=rHeight+lb:getContentSize().height+5
                    end
                    cellHeight=cellHeight+rHeight+10
                end
                -- 需要此树的研发点数
                if enableRequireSubTreeLv and enableRequireSubTreeLv>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_tree_level")..enableRequireSubTreeLv,G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    local rHeight=lb1:getContentSize().height+5
                    cellHeight=cellHeight+rHeight+10
                end
                -- 需要玩家等级 
                if enableRequirePlayerLv and enableRequirePlayerLv>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_player_level")..enableRequirePlayerLv,G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    local rHeight=lb1:getContentSize().height+5
                    cellHeight=cellHeight+rHeight+10
                end
            end
        end
        return cellHeight
    end

    -- 这个小dialog的高度
    local bgHeight=getCellHeight() + 160 
    if bgHeight>size.height then
        bgHeight=size.height
    end
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgSize=CCSize(size.width,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchDialog()
      
    end
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    -- self:userHandler()

    local fsize = 30
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=20
    end

    local titleLb=GetTTFLabel(name,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)


    self.refreshData={}
    local spaceY=0
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local bgHeight=getCellHeight()
            local tmpSize=CCSizeMake(bgWidth,bgHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local bgHeight=getCellHeight()
            local curLevel=alienTechVoApi:getTechLevel(techId) or 0
            local maxLevel=maxLv
            local addTb
            local addAttrHeight=0
            if curLevel<maxLevel then
                addTb=addAttrTb[curLevel+1] or {}
            else
                addTb=addAttrTb[maxLevel] or {}
            end
            if addTb and SizeOfTable(addTb)>0 then
                addAttrHeight=SizeOfTable(addTb)*80
            else
                if talentType and talentType==3 then
                    for k,v in pairs(effectTroops) do
                        local tankId=v
                        local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                        local unlockDescLb1=GetTTFLabelWrap(getlocal("alien_tech_unlock_tank_upgrade",{getlocal(tankCfg[tid].name)}),G_t4,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        addAttrHeight=addAttrHeight+unlockDescLb1:getContentSize().height+10  
                    end
                end
            end

            local rHeight=0
            local spaceX=30
            local tSize=100
            local tIcon=CCSprite:createWithSpriteFrameName(icon)
            local tScale=tSize/tIcon:getContentSize().width
            tIcon:setScale(tScale)
            tIcon:setPosition(ccp(tSize/2+spaceX,bgHeight-tSize/2+spaceY))
            cell:addChild(tIcon,2)
            if subIcon and subIcon~="" then
                local tSubIcon=CCSprite:createWithSpriteFrameName(subIcon)
                tSubIcon:setPosition(ccp(tSubIcon:getContentSize().width/2+10,tIcon:getContentSize().height-tSubIcon:getContentSize().height/2-10))
                tIcon:addChild(tSubIcon,1)
            end

            local levelLb=GetTTFLabel(getlocal("fightLevel",{curLevel}),G_t11)
            levelLb:setAnchorPoint(ccp(0,0.5))
            levelLb:setPosition(ccp(tSize+spaceX+10,bgHeight-levelLb:getContentSize().height/2+spaceY))
            cell:addChild(levelLb)
            -- levelLb:setColor(G_ColorYellowPro)

            local lx,ly=levelLb:getPosition()
            if curLevel<maxLevel then
                local aIcon = CCSprite:createWithSpriteFrameName("alienTechArrow.png")
                aIcon:setAnchorPoint(ccp(0,0.5))
                aIcon:setPosition(ccp(lx+levelLb:getContentSize().width+10,ly))
                cell:addChild(aIcon)

                local nextLevelLb=GetTTFLabel(getlocal("fightLevel",{curLevel+1}),G_t11)
                nextLevelLb:setAnchorPoint(ccp(0,0.5))
                nextLevelLb:setPosition(ccp(lx+levelLb:getContentSize().width+aIcon:getContentSize().width+20,ly))
                cell:addChild(nextLevelLb)
                -- nextLevelLb:setColor(G_ColorYellowPro)

                hasTotalPoint=alienTechVoApi:getPointByType(tType)
                local descStr = desc.." "..getlocal("alien_tech_now_tech_point",{hasTotalPoint})
                -- 需要研发点数
                local descLb=GetTTFLabelWrap(descStr,G_t11,CCSize(bgWidth-tSize-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                descLb:setAnchorPoint(ccp(0,0))
                descLb:setPosition(ccp(lx,tIcon:getPositionY()-tIcon:getContentSize().height*tScale/2+5))
                cell:addChild(descLb,1)
                -- -- 当前研发点数
                -- local nowPointLb = GetTTFLabelWrap(,20,CCSize(bgWidth-tSize-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                -- nowPointLb:setAnchorPoint(ccp(0,0.5))
                -- nowPointLb:setPosition(ccp(descLb:getPositionX()+descLb:getContentSize().width+8,descLb:getPositionY()))
                -- nowPointLb:setVisible(false)
                -- cell:addChild(nowPointLb,1)
                if needPoint<=0 then
                    descLb:setVisible(false)
                elseif hasTotalPoint and hasTotalPoint<needPoint then
                    descLb:setColor(G_ColorRed)
                end

                -- 所需的前置科技等级
                if enableRequireLv and SizeOfTable(enableRequireLv)>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_front_tech"),G_t4,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    lb1:setAnchorPoint(ccp(0,1))
                    lb1:setPosition(ccp(lx-tSize-10,bgHeight-65+spaceY-50))
                    cell:addChild(lb1,1)
                    rHeight=lb1:getContentSize().height+5
                    for k,v in pairs(enableRequireLv) do
                        local lb=GetTTFLabelWrap(getlocal("alien_tech_level_tech",{alienTechVoApi:getTechName(k),v}),G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        lb:setAnchorPoint(ccp(0,1))
                        lb:setPosition(ccp(lx-tSize-10,bgHeight-65+spaceY-50-rHeight))
                        if alienTechVoApi:getTechLevel(k)>=v then
                          lb:setColor(G_ownedColor)
                        else
                            lb:setColor(G_ColorRed)
                        end
                        cell:addChild(lb,1)
                        rHeight=rHeight+lb:getContentSize().height+5
                    end
                    rHeight=rHeight+10
                end
                -- 需要此树的研发点数
                if enableRequireSubTreeLv and enableRequireSubTreeLv>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_tree_level")..enableRequireSubTreeLv,G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    lb1:setAnchorPoint(ccp(0,1))
                    lb1:setPosition(ccp(lx-tSize-10,bgHeight-65+spaceY-50-rHeight))
                    cell:addChild(lb1,1)
                    rHeight=rHeight+lb1:getContentSize().height+5
                    rHeight=rHeight+10

                    local requireTreeId = tCfg[alienTechCfg.keyCfg.unlockTreeId]
                    if requireTreeId then
                        local treeCfg = alienTechCfg.subtree[requireTreeId]
                        if treeCfg and treeCfg.tech then
                            local pointSum = 0
                            for k,v in pairs(treeCfg.tech) do
                                pointSum = pointSum + alienTechVoApi:getTechLevel(v)
                            end
                            if pointSum<enableRequireSubTreeLv then
                                lb1:setColor(G_ColorRed)
                              else
                                lb:setColor(G_ownedColor)
                            end
                        end 
                    end
                end
                -- 需要玩家等级 
                if enableRequirePlayerLv and enableRequirePlayerLv>0 then
                    local lb1=GetTTFLabelWrap(getlocal("alien_tech_need_player_level")..enableRequirePlayerLv,G_t11,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    lb1:setAnchorPoint(ccp(0,1))
                    lb1:setPosition(ccp(lx-tSize-10,bgHeight-65+spaceY-50-rHeight))
                    cell:addChild(lb1,1)
                    rHeight=rHeight+lb1:getContentSize().height+5
                    rHeight=rHeight+10

                    if playerVoApi:getPlayerLevel()<enableRequirePlayerLv then
                        lb1:setColor(G_ColorRed)
                      else
                        lb:setColor(G_ownedColor)
                    end
                end
            else
                bgHeight = bgHeight - 30
                -- 满级时调整等级位置
                tIcon:setPosition(ccp(bgWidth/2,bgHeight-tSize/2+spaceY))
                levelLb:setAnchorPoint(ccp(0.5,0.5))
                levelLb:setPosition(ccp(bgWidth/2,tIcon:getPositionY()+tIcon:getContentSize().height*tScale/2+levelLb:getContentSize().height/2+4))
                -- 背景光特效
                local bgParticle = CCParticleSystemQuad:create("public/superEquip/superEquipGetyellow.plist")
                bgParticle:setPositionType(kCCPositionTypeGrouped)
                bgParticle:setPosition(tIcon:getPosition())
                bgParticle:setAutoRemoveOnFinish(true) -- 自动移除
                bgParticle:setScale(0.86)
                cell:addChild(bgParticle,1)

                -- 满级显示背景框
                local borderSp = LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),function () end)
                borderSp:setContentSize(CCSizeMake(108,108))
                borderSp:setAnchorPoint(ccp(0.5,0.5))
                borderSp:setPosition(tIcon:getPosition())
                cell:addChild(borderSp,3)

                -- 抽奖的亮晶晶特效
                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPositionType(kCCPositionTypeGrouped)
                starParticleS:setPosition(tIcon:getPosition())
                starParticleS:setAutoRemoveOnFinish(true) -- 自动移除
                starParticleS:setScale(1.5)
                cell:addChild(starParticleS,3)
            end
            
            local index=0
            if addTb and SizeOfTable(addTb)>0 then
                for k,v in pairs(addTb) do
                    local attrStr,skillType=alienTechVoApi:getAddAttrStr(k)
                    local attrLb=GetTTFLabel(attrStr,G_t4)
                    attrLb:setAnchorPoint(ccp(0,0.5))
                    attrLb:setPosition(ccp(spaceX+45,bgHeight-attrLb:getContentSize().height/2-120-index*80+spaceY-rHeight))
                    cell:addChild(attrLb)
                    -- attrLb:setColor(G_ColorYellowPro)


                    local proScaleX=1
                    local curNum,nextNum=alienTechVoApi:getTechValue(techId,k)
                    local maxNum=addAttrTb[maxLevel][k]
                    if skillType==1 then
                        maxNum=1
                    else
                        maxNum=addAttrTb[maxLevel][k]
                    end
                    if nextNum>maxNum then
                        nextNum=maxNum
                    end
                    local attrPercent=(nextNum/maxNum)*100
                    local attrPercentStr=getlocal("scheduleChapter",{nextNum,maxNum})
                    
                    local curNum=0
                    if curLevel>0 and curLevel<=maxLevel then
                        curNum=addAttrTb[curLevel][k] or 0
                    end
                    if curNum>maxNum then
                        curNum=maxNum
                    end
                    local attrPercent1=(curNum/maxNum)*100
                    local attrPercentStr1=getlocal("scheduleChapter",{curNum,maxNum})

                    if skillType~=1 then
                        if k and tonumber(k) then
                            local sType=tonumber(k)
                            if sType==102 or sType==103 or sType==104 or sType==105 or sType==110 or sType==111 then
                                attrPercentStr=getlocal("alien_tech_scheduleChapter",{nextNum,maxNum})
                                attrPercentStr1=getlocal("alien_tech_scheduleChapter",{curNum,maxNum})
                            end
                        end
                    end

                    AddProgramTimer(cell,ccp(bgWidth/2,bgHeight-attrLb:getContentSize().height-140-index*80+spaceY-rHeight),101+index,201+index,attrPercentStr,"alien_tech_add_bar_bg.png","alien_tech_add_bar.png",301+index,proScaleX,nil,120,20,nil,true)
                    local attrProgress=tolua.cast(cell:getChildByTag(101+index),"CCProgressTimer")
                    tolua.cast(cell:getChildByTag(301+index),"CCSprite"):setVisible(false)
                    if attrProgress then
                        tolua.cast(attrProgress:getChildByTag(201+index),"CCLabelTTF"):setVisible(false)
                        attrProgress:setPercentage(attrPercent)
                    end

                    AddProgramTimer(cell,ccp(bgWidth/2,bgHeight-attrLb:getContentSize().height-140-index*80+spaceY-rHeight),1001+index,2001+index,attrPercentStr1,"alien_tech_add_bar_bg.png","alien_tech_add_bar.png",3001+index,proScaleX,nil,nil,20,nil,true)
                    attrProgress1=tolua.cast(cell:getChildByTag(1001+index),"CCProgressTimer")
                    if attrProgress1 then
                        attrProgress1:setPercentage(attrPercent1)
                        tolua.cast(attrProgress1:getChildByTag(2001+index),"CCLabelTTF"):setString(attrPercentStr1)
                    end
                    
                    index=index+1
                end
            else
                if talentType and talentType==3 then
                    local tempPosy=bgHeight-120-index*80+spaceY-rHeight
                    for k,v in pairs(effectTroops) do
                        local tankId=v
                        local tid=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
                        local unlockDescLb=GetTTFLabelWrap(getlocal("alien_tech_unlock_tank_upgrade",{getlocal(tankCfg[tid].name)}),G_t4,CCSize(bgWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                        unlockDescLb:setAnchorPoint(ccp(0.5,1))
                        unlockDescLb:setPosition(ccp(self.bgSize.width/2,tempPosy-10))
                        cell:addChild(unlockDescLb)
                        -- unlockDescLb:setColor(G_ColorYellowPro)
                        tempPosy=tempPosy-(unlockDescLb:getContentSize().height+10)
                    end
                end
            end

            local iSize=100
            if curLevel<maxLevel then
                local costTb=resourceConsume[curLevel+1]
                local itemTb=FormatItem(costTb)
                if itemTb and SizeOfTable(itemTb)>0 then
                    local bgSp2=CCSprite:createWithSpriteFrameName("RankBtnTab_Down.png")
                    bgSp2:setAnchorPoint(ccp(0,0))
                    bgSp2:setPosition(ccp(spaceX,bgHeight-190-addAttrHeight+spaceY-rHeight))
                    cell:addChild(bgSp2)
                    local subLb2=GetTTFLabelWrap(getlocal("alien_tech_consume_material"),22,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    subLb2:setPosition(getCenterPoint(bgSp2))
                    bgSp2:addChild(subLb2) 
                    
                    for k,v in pairs(itemTb) do
                        local index=0
                        if v.type=="p" then
                            index=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                        elseif v.type=="o" then
                            index=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                        elseif v.type=="r" then
                            index=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))+100000
                        end
                        v.index=index
                    end
                    local function sortFunc(a,b)
                        if a and b and a.index and b.index then
                            return a.index<b.index
                        end
                    end
                    table.sort(itemTb,sortFunc)
                    for k,v in pairs(itemTb) do
                        if v then
                            -- 检查tableview是否滑动
                            local function checkTvScroll()
                                if self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                                    return true
                                else
                                    return false
                                end
                            end
                            -- 如果是异星资源，则显示玩家拥有的数量
                            if v.type=="r" then
                                v.hasNum = alienTechVoApi:getAlienResByType(v.key)
                            end
                            local icon,icScale=G_getItemIcon(v,iSize,true,layerNum,checkTvScroll,nil,nil)
                            local px,py=spaceX+iSize/2+(k-1)*(iSize+30),bgHeight-iSize/2-200-addAttrHeight+spaceY-rHeight
                            icon:setPosition(ccp(px,py))
                            icon:setTouchPriority(-(layerNum-1)*20-3)
                            cell:addChild(icon)

                            local vo =activityVoApi:getActivityVo("aliencard")
                            if vo and activityVoApi:isStart(vo) then
                              if vo.openId2 and vo.openId2==tid then
                                local zheSp = CCSprite:createWithSpriteFrameName("alienTechArrow.png")
                                  zheSp:setAnchorPoint(ccp(0,0))
                                  zheSp:setPosition(ccp(px,py+60))
                                  cell:addChild(zheSp,10)
                              end
                            end

                            local fontSize = G_t5
                            if G_getCurChoseLanguage() =="ru" then
                              fontSize = 17
                            end

                            local name=v.name
                            local nameLb=GetTTFLabelWrap(name,fontSize,CCSize(iSize+20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            nameLb:setPosition(ccp(px,py-iSize/2-30))
                            cell:addChild(nameLb,1)

                            local num=v.num
                            if acAliencardVoApi and tIcon and v.type~="o" then
                              local sp,zheNum=acAliencardVoApi:getHotIcon(nil,tid,cell,ccp(px-iSize*0.5,py+iSize*0.5-10))
                              if sp and zheNum then
                                num=math.ceil(v.num*zheNum)
                              end
                            end
                            local numLb=GetTTFLabel("x"..num,G_t6)
                            numLb:setAnchorPoint(ccp(1,0))
                            numLb:setPosition(ccp(icon:getContentSize().width-10,5))
                            icon:addChild(numLb,1)
                            numLb:setScale(1/icScale)

                            local color=G_ColorWhite
                            if v.type=="u" then
                                local pKey
                                if v.key=="gem" then
                                    pKey="gems"
                                else
                                    pKey=v.key
                                end
                                if playerVo[pKey] and playerVo[pKey]<num then
                                    color=G_ColorRed
                                end
                            elseif v.type=="p" then
                                local proid=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                                local pNum=bagVoApi:getItemNumId(proid)
                                if pNum and pNum<num then
                                    color=G_ColorRed
                                end
                            elseif v.type=="o" then
                                local tid=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                                local tNum=tankVoApi:getTankCountByItemId(tid)
                                if tNum and tNum<num then
                                    color=G_ColorRed
                                end
                            elseif v.type=="r" then
                                local rNum=alienTechVoApi:getAlienResByType(v.key)
                                if rNum and rNum<num then
                                    color=G_ColorRed
                                end
                            end
                            numLb:setColor(color)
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width,self.bgSize.height-180),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.refreshData.tableView:setPosition(ccp(0,110))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    --升级
    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function upgradeTechCallback()
            
            if callback then
                callback()
            end

            local teLevel=alienTechVoApi:getTechLevel(techId)
            if teLevel>=maxLv then
                if self.refreshData.upgradeBtn then
                    self.refreshData.upgradeBtn:setVisible(false)
                    self.refreshData.upgradeBtn:setEnabled(false)
                end
                -- 归0，重新计算cellHeight
                cellHeight = 0
                -- 改变尺寸
                local newBgHeight=getCellHeight()+160 
                if newBgHeight>size.height then
                    newBgHeight=size.height
                end
                self.bgSize = CCSizeMake(size.width,newBgHeight)
                self.bgLayer:setContentSize(self.bgSize)

                -- 标题更新位置
                titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))

                local titleBg = CCSprite:createWithSpriteFrameName("dwTitleBgBlue.png")
                titleBg:setPosition(ccp(size.width/2,80))
                dialogBg:addChild(titleBg)

                local upMaxLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"),G_t5,CCSize(titleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                upMaxLb:setAnchorPoint(ccp(0.5,0.5))
                upMaxLb:setPosition(getCenterPoint(titleBg))
                titleBg:addChild(upMaxLb,1)

                if self.refreshData and self.refreshData.tableView then
                    self.refreshData.tableView:removeFromParentAndCleanup(true)
                    self.refreshData.tableView = nil

                    local hd= LuaEventHandler:createHandler(tvCallBack)
                    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width,self.bgSize.height-180),nil)
                    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
                    self.refreshData.tableView:setPosition(ccp(0,110))
                    self.refreshData.tableView:setMaxDisToBottomOrTop(120)
                    self.bgLayer:addChild(self.refreshData.tableView,2)
                end
            else
                if self.refreshData and self.refreshData.tableView~=nil then
                    self.refreshData.tableView:reloadData()
                end
                -- -- 按钮点击加粒子特效
                local levelUpParticle = CCParticleSystemQuad:create("public/alienTech/alien_tech_level_up.plist")
                levelUpParticle:setPositionType(kCCPositionTypeGrouped)
                levelUpParticle:setPosition(ccp(80,bgHeight-135))
                levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
                self.bgLayer:addChild(levelUpParticle,10)
            end
        end
        alienTechVoApi:upgradeTech(techId,upgradeTechCallback)
    end
    local upgradeItem
    if rightBtnStr and rightBtnStr~="" then
        cancleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",upgradeHandler,2,rightBtnStr,25)
    else
        upgradeItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",upgradeHandler,2,getlocal("upgradeBuild"),25)
    end
    local upgradeMenu=CCMenu:createWithItem(upgradeItem)
    upgradeMenu:setPosition(ccp(size.width/2,60))
    upgradeMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(upgradeMenu)
    if isUnlock==true then
    else
        upgradeItem:setEnabled(false)
    end
    self.refreshData.upgradeBtn=upgradeItem

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function () end)
    bottomforbidSp:setContentSize(CCSize(size.width,110))
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setOpacity(0)
    dialogBg:addChild(bottomforbidSp)

    -- --确定
    -- local function sureHandler()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     self:close()
    -- end
    -- local leftStr=getlocal("ok")
    -- if leftBtnStr and leftBtnStr~="" then
    --     leftStr=leftBtnStr
    -- end
    -- local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,leftStr,25)
    -- local sureMenu=CCMenu:createWithItem(sureItem);
    -- sureMenu:setPosition(ccp(120,60))
    -- sureMenu:setTouchPriority(-(layerNum-1)*20-5);
    -- dialogBg:addChild(sureMenu)
    -- self.refreshData.sureBtn=sureMenu

    local teLv=alienTechVoApi:getTechLevel(techId)
    if teLv>=maxLv then
        self.refreshData.upgradeBtn:setVisible(false)
        self.refreshData.upgradeBtn:setEnabled(false)
        -- self.refreshData.sureBtn:setPosition(ccp(size.width/2,60))

        local titleBg = CCSprite:createWithSpriteFrameName("dwTitleBgBlue.png")
        titleBg:setPosition(ccp(size.width/2,80))
        dialogBg:addChild(titleBg)

        local upMaxLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"),G_t5,CCSize(titleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        upMaxLb:setAnchorPoint(ccp(0.5,0.5))
        upMaxLb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(upMaxLb,1)
    end


    local function touchLuaSpr()
         if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback(true)
        end
        self:close()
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


function smallDialog:initFormationDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,type,isShowTank,tankLayerParent)
    self.isTouch=false
    self.isUseAmi=isuseami

    if type == 1 then
        -- 战机革新死斗技能解锁
        if planeZjgxVoApi:checkSwitchOpen() == true then
            size.height=size.height+150
        end
    end
    
    self.bgSize=size
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(640, size.height, title, close, layerNum, 9)

    
    self:show()
    self.refreshData={}

    local bgWidth=G_SW
    local bgHeight=self.bgSize.height

    local topHeight = 0
    if type == 1 then
        -- 战机革新死斗技能解锁
        if planeZjgxVoApi:checkSwitchOpen() == true then
            topHeight = 182
            local topBgSp = G_addScale9Sp(self.bgLayer, ccp(bgWidth/2, bgHeight - 70), "grayAlphaCommonBG.png", CCRect(10,10,1,1), CCSizeMake(bgWidth-20, topHeight-10), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=4, layerNum=layerNum})
            -- 标题
            local topTitleLb = G_addLb(topBgSp, ccp(G_getW(topBgSp)/2, G_getH(topBgSp)-5), getlocal("plane_skill_deathFight_formation"), G_getLS(20,18), {anchorCcp=ccp(0.5, 1), childNum=1, fColor=G_ColorWhite})
            -- 按钮
            local function showFormation()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
                G_closeAllCommonDialog()
                planeZjgxVoApi:showSetFormationDialog(layerNum+1)
                self:close()
            end
            local formatItem = G_addBtn(topBgSp, layerNum, ccp(G_getW(topBgSp)/2,10), getlocal("mainOpt"), "newUI_btn1.png", "newUI_btn1.png", showFormation, {anchorCcp=ccp(0.5,0), childNum=1, touchNum=5})
        end
    end
    local isMoved=false
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(G_SW,250*2)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local num=0
            if playerCfg.formation then
                num=SizeOfTable(playerCfg.formation)
            end
            for idxj=1,2 do
                for i=1,3 do
                    local idx=i+(idxj-1)*3
                    local cfg=playerCfg.formation[idx]
                    local sx=G_getCenterSx(G_SW,191,3,15)+(i-1)*(191+15)
                    local sy=idxj==1 and 250*2 or 250
                    -- print("fjsldjfdlsfjsldfj", i, idxj, idx, num)
                    local bgSprie=G_addScale9Sp(cell, ccp(sx,sy), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(190,230), {anchorCcp=ccp(0.5,1)} )
                    local bkgW=G_getW(bgSprie)
                    local bkgH=G_getH(bgSprie)

                    G_addSp(bgSprie, ccp(bkgW*0.5,bkgH-10), "troops_save2.png", {anchorCcp=ccp(0.5,1), childNum=1})

                    G_addWrapLb(bgSprie, ccp(5, 120), getlocal("formation_index",{idx}), G_getLS(22,18), bkgW-10, {anchorCcp=ccp(0,0.5), childNum=5, lbType="center"})

                    if idx>num then
                        G_addWrapLb(bgSprie, ccp(5, 35), getlocal("building_not_open"), G_getLS(22,18), bkgW-10, {anchorCcp=ccp(0,0.5), childNum=5, lbType="center", fColor=G_ColorRed})
                    else
                        local scale=0.9
                        local needVip=playerCfg.formation[idx] or 0
                        if needVip and playerVoApi:getVipLevel()<needVip then
                            G_addWrapLb(bgSprie, ccp(5, 80), getlocal("vip_open",{needVip}), G_getLS(22,18), bkgW-10, {anchorCcp=ccp(0,0.5), childNum=5, lbType="center", fColor=G_ColorRed})

                            local function rechargeHandler()
                                if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                                    if G_checkClickEnable()==false then
                                        do
                                            return
                                        end
                                    else
                                        base.setWaitTime=G_getCurDeviceMillTime()
                                    end
                                    PlayEffect(audioCfg.mouseClick)

                                    vipVoApi:showRechargeDialog(layerNum)
                                    self:close()
                                end
                            end
                            local rechargeItem=GetButtonItem(G_UI_Btn4,G_UI_Btn4,G_UI_Btn4,rechargeHandler,nil,getlocal("recharge"),G_troopsFSize)
                            rechargeItem:setScale(scale)
                            local rechargeMenu=CCMenu:createWithItem(rechargeItem)
                            rechargeMenu:setPosition(ccp(bkgW*0.5,35))
                            rechargeMenu:setTouchPriority(-(layerNum-1)*20-2)
                            bgSprie:addChild(rechargeMenu,2)
                        else
                            local isSaved,tank,hero,equipId,planePos,equipSkill,aiTb,airShipId,mechaId=G_getFormationByIndex(idx,type)
                            tank = G_fixFleetTroopNum(type,tank)
                            local function storageHandler()
                                if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                                    if G_checkClickEnable()==false then
                                        do
                                            return
                                        end
                                    else
                                        base.setWaitTime=G_getCurDeviceMillTime()
                                    end
                                    PlayEffect(audioCfg.mouseClick)

                                    local tankTab=tankVoApi:getTanksTbByType(type)
                                    local heroTab=heroVoApi:getTroopsHeroList()
                                    local equipId = superEquipVoApi:getTmpEquip(type)
                                    local planePos = planeVoApi:getTmpEquip(type)
                                    local equipSkill = redEquipVoApi:getTmpEquipSkill()
                                    local aiTb = AITroopsFleetVoApi:getAITroopsTb()
                                    local airshipId = warAirShipTroopsVoApi:getTempAirShipId(type)
                                    local mechaId = mechaTroopsVoApi:getTempMechaId(type)
                                    G_setFormationByIndex(idx,tankTab,heroTab,equipId,type,planePos,equipSkill,aiTb,airshipId,mechaId)
                                
                                    if self.refreshData.tableView then
                                        local recordPoint=self.refreshData.tableView:getRecordPoint()
                                        self.refreshData.tableView:reloadData()
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    end

                                    self:close()
                                end
                            end
                            local saveItem
                            local pos
                            if isSaved==true then
                                saveItem = GetButtonItem(G_UI_Btn4,G_UI_Btn4,G_UI_Btn4,storageHandler,nil,getlocal("cover"),G_troopsFSize)
                                pos=ccp(bkgW*0.5,80)
                            else
                                saveItem = GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,storageHandler,nil,getlocal("storage"),G_troopsFSize)
                                pos=ccp(bkgW*0.5,25)
                            end
                            saveItem:setScale(scale)
                            local saveMenu=CCMenu:createWithItem(saveItem)
                            saveMenu:setPosition(pos)
                            saveMenu:setTouchPriority(-(layerNum-1)*20-2)
                            bgSprie:addChild(saveMenu,2)


                            if isSaved==true then
                                G_addSp(bgSprie, ccp(bkgW*0.5,bkgH-10), "troops_save1.png", {anchorCcp=ccp(0.5,1), childNum=1})
                                local function readHandler()
                                    if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                                        if G_checkClickEnable()==false then
                                            do
                                                return
                                            end
                                        else
                                            base.setWaitTime=G_getCurDeviceMillTime()
                                        end
                                        PlayEffect(audioCfg.mouseClick)

                                        if type>=7 and type<=10 then
                                        else
                                            if type==45 then
                                              if championshipWarVoApi:isTroopsCanUse(tank,hero)==false then
                                                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_troop_disuseable"), 30)
                                                do return end
                                              end
                                            end
                                            -- if type == 3 then
                                            --   heroVoApi:setHeroTroopsByType(3, hero)
                                            --   AITroopsFleetVoApi:setAITroopsByType(3, aiTb)
                                            -- end

                                            -- 飞艇信息
                                            if airShipId and airShipId ~= "" and warAirShipVoApi:checkSysOpen(false) == true then
                                                if warAirShipTroopsVoApi:isOut(airShipId) ~= true then
                                                    warAirShipTroopsVoApi:setTempAirShipId(type, airShipId)
                                                end
                                            elseif airShipId == nil or airShipId == "" or warAirShipVoApi:checkSysOpen(false) == false then
                                                warAirShipTroopsVoApi:setTempAirShipId(type, nil)
                                            end

                                            -- 机甲信息
                                            if mechaId and mechaId ~= "" and mechaVoApi:checkSwitch() == true then
                                                if mechaTroopsVoApi:isOut(mechaId) ~= true then
                                                    mechaTroopsVoApi:setTempMechaId(type, mechaId)
                                                end
                                            elseif mechaId == nil or mechaId == "" or mechaVoApi:checkSwitch() == false then
                                                mechaTroopsVoApi:setTempMechaId(type, nil)
                                            end

                                            for k,v in pairs(tank) do
                                                if v and SizeOfTable(v)>0 then
                                                    tankVoApi:setTanksByType(type,k,v[1],v[2])
                                                else
                                                    tankVoApi:deleteTanksTbByType(type,k)
                                                end
                                            end
                                            -- print("sdljflsdjfldsfjlsdjflds", type)
                                            -- G_dayin(aiTb)
                                            G_updateSelectTankLayer(type,tankLayerParent,layerNum-1,isShowTank,tank,hero,equipId,planePos,equipSkill,aiTb,airShipId,mechaId)
                                        end

                                        if callback then
                                            callback(tank,hero)
                                        end

                                        self:close()
                                    end
                                end
                                local readItem = GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,readHandler,nil,getlocal("read"),G_troopsFSize)
                                readItem:setScale(scale)
                                local readMenu=CCMenu:createWithItem(readItem)
                                readMenu:setPosition(ccp(bkgW*0.5,25))
                                readMenu:setTouchPriority(-(layerNum-1)*20-2)
                                bgSprie:addChild(readMenu,2)
                            end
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,250*2),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(0,60))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    self:addForbidSp(self.bgLayer,size,layerNum)


    return self.dialogLayer
end

function smallDialog:initActivateDefendersDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback)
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
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-9,self.bgSize.height-closeBtnItem:getContentSize().height-9))
    self.bgLayer:addChild(self.closeBtn,2)
    
    if title then
        local titleLb=GetTTFLabel(title,22)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-10))
        dialogBg:addChild(titleLb)
    end

    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {"\n",getlocal("serverwarteam_donate_tip5"),"\n",getlocal("serverwarteam_donate_tip4"),"\n",getlocal("serverwarteam_donate_tip3"),"\n",getlocal("serverwarteam_donate_tip2"),"\n",getlocal("serverwarteam_donate_tip1"),"\n"}
        local tabColor = {nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil,G_ColorYellow,nil}
        local td=smallDialog:new()
        local dialog1=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog1,layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
    infoItem:setScale(1)
    -- infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem)
    -- infoBtn:setAnchorPoint(ccp(1,1))
    infoBtn:setPosition(ccp(self.bgSize.width-50,self.bgSize.height-80))
    infoBtn:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(infoBtn,3)

    self.type="activateDefendersDialog"
    self.refreshData={}
    base:addNeedRefresh(self)

    local baseDonateTimeCfg=serverWarTeamVoApi:getBaseDonateTimeCfg()
    local donateGems=serverWarTeamCfg.baseDonateGem
    local resItem=serverWarTeamVoApi:getBaseDonateResCfg()
    local resType=resItem.key
    local resNum=resItem.num
    local roundID=1


    local bgWidth=self.bgSize.width
    local bgHeight=self.bgSize.height


    local baseDonateNum=serverWarTeamVoApi:getBaseDonateNum()
    local baseNum=0
    for k,v in pairs(serverWarTeamCfg.baseDonateTime) do
        if baseDonateNum>=v then
            baseNum=baseNum+serverWarTeamCfg.baseDonateNum[k]
        end
    end
    self.refreshData.descLb=GetAllTTFLabel(getlocal("serverwarteam_has_base_defenders",{baseNum}),G_getLS(22,18),ccp(0.5,0.5),ccp(bgWidth/2,bgHeight-75),dialogBg,1,nil,CCSize(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.refreshData.descLb=GetAllTTFLabel("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",25,ccp(0.5,0.5),ccp(bgWidth/2,bgHeight-115),dialogBg,1,nil,CCSize(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)


    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local cellNum=0
            if baseDonateTimeCfg and SizeOfTable(baseDonateTimeCfg)>0 then
                cellNum=SizeOfTable(baseDonateTimeCfg)
            end
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth=self.bgSize.width-0
            local cellHeight=55
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellWidth=self.bgSize.width-0
            local cellHeight=55

            local function touch()
            end
            local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_logTitleBg2.png",CCRect(20, 20, 1, 1),touch)
            bgSprie:setContentSize(CCSizeMake(cellWidth-30,cellHeight-5))
            bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            bgSprie:setIsSallow(false)
            bgSprie:setTouchPriority(-(layerNum-1)*20-2)
            cell:addChild(bgSprie,1)

            local bgHeight=bgSprie:getContentSize().height
            local defendersName=getlocal("serverwarteam_base_defenders").."x"..serverWarTeamCfg.baseDonateNum[idx+1]
            local defendersNameLb=GetAllTTFLabel(defendersName,G_getLS(22,18),ccp(0,0.5),ccp(20,bgHeight/2),bgSprie,1,nil,CCSize(cellWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)

            local needTime=baseDonateTimeCfg[idx+1]
            local baseDonateNum=serverWarTeamVoApi:getBaseDonateNum()
            local scheduleLb=GetAllTTFLabel(getlocal("scheduleChapter",{baseDonateNum,needTime}),G_getLS(22,18),ccp(0.5,0.5),ccp(cellWidth-80,bgHeight/2),bgSprie,1,nil)
            

            local function checkHandler()
                if self and self.refreshData and self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    serverWarTeamVoApi:showBaseDefendersInfoDialog(layerNum,defendersName,idx+1)
                end
            end
            local checkItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",checkHandler,nil,getlocal("alliance_list_check_info"),25)
            local scale=0.8
            checkItem:setScale(scale)
            local checkMenu=CCMenu:createWithItem(checkItem)
            checkMenu:setPosition(ccp(cellWidth-110,bgHeight/2))
            checkMenu:setTouchPriority(-(layerNum-1)*20-2)
            bgSprie:addChild(checkMenu)

            if baseDonateNum>=needTime then
                scheduleLb:setVisible(false)
                checkItem:setVisible(true)
                checkItem:setEnabled(true)
            else
                scheduleLb:setVisible(true)
                checkItem:setVisible(false)
                checkItem:setEnabled(false)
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
    local cellWidth=self.bgLayer:getContentSize().width-0
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,300),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(0,190))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)

    self:addForbidSp(self.bgLayer,size,layerNum)


    local iconHeight=165
    local iconSize=40
    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(0.5,0.5))
    iconGold:setPosition(ccp(150-45,iconHeight))
    self.bgLayer:addChild(iconGold,1)
    iconGold:setScale(iconSize/iconGold:getContentSize().width)
    local gemsLb=GetAllTTFLabel(donateGems,30,ccp(0.5,0.5),ccp(150+25,iconHeight),self.bgLayer,1,G_ColorYellowPro)
    if donateGems>playerVoApi:getGems() then
        gemsLb:setColor(G_ColorRed)
    end

    local iconRes=CCSprite:createWithSpriteFrameName("IconOre.png")
    iconRes:setAnchorPoint(ccp(0.5,0.5))
    iconRes:setPosition(ccp(size.width-150-50,iconHeight))
    self.bgLayer:addChild(iconRes,1)
    iconRes:setScale(iconSize/iconRes:getContentSize().width)
    local resLb=GetAllTTFLabel(FormatNumber(resNum),30,ccp(0.5,0.5),ccp(size.width-150+20,iconHeight),self.bgLayer,1,G_ColorYellowPro)
    if playerVo[resType] and resNum>playerVo[resType] then
        resLb:setColor(G_ColorRed)
    end

    local btnHeight=115
    --金币捐献
    local function gemsDonateHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if(allianceVoApi:getJoinTime()>0 and allianceVoApi:getJoinTime()>(G_getWeeTs(serverWarTeamVoApi.startTime)+serverWarTeamCfg.preparetime*86400))then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_cannot_donate_base"),nil,layerNum+1)
            do return end
        end

        if serverWarTeamVoApi:canJoinBattleLvLimit()==false then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_cannot_donate_base1",{serverWarTeamCfg.joinlv}),nil,layerNum+1)
            do return end
        end

        local needGem=donateGems-playerVoApi:getGems()
        if needGem>0 then
            GemsNotEnoughDialog(nil,nil,needGem,layerNum+1,donateGems)
            do return end
        else
            local function sureHandler()
                local function sureCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        playerVoApi:setGems(playerVoApi:getGems()-donateGems)
                        if sData.data then
                            serverWarTeamVoApi:setBaseDonateInfo(sData.ts,sData.data.basedonatenum,sData.data.basetroops)
                        end                 

                        if self and self.refreshData then
                            if self.refreshData.tableView then
                                self.refreshData.tableView:reloadData()
                            end
                            if self.refreshData.descLb then
                                local baseDonateNum=serverWarTeamVoApi:getBaseDonateNum()
                                local baseNum=0
                                for k,v in pairs(serverWarTeamCfg.baseDonateTime) do
                                    if baseDonateNum>=v then
                                        baseNum=baseNum+serverWarTeamCfg.baseDonateNum[k]
                                    end
                                end
                                self.refreshData.descLb:setString(getlocal("serverwarteam_has_base_defenders",{baseNum}))
                            end
                        end
                        if donateGems>playerVoApi:getGems() then
                            gemsLb:setColor(G_ColorRed)
                        end
                        if playerVo[resType] and resNum>playerVo[resType] then
                            resLb:setColor(G_ColorRed)
                        end

                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_donate_success"),30)
                    
                        
                        local cfg=serverWarTeamVoApi:getBaseDonateTimeCfg()
                        if serverWarTeamVoApi:getBaseDonateNum()>=cfg[SizeOfTable(cfg)] then
                            if self.refreshData then
                                if self.refreshData.gemsDonateItem then
                                    self.refreshData.gemsDonateItem:setEnabled(false)
                                end
                                if self.refreshData.resDonateItem then
                                    self.refreshData.resDonateItem:setEnabled(false)
                                end
                            end
                        end
                        
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance and sData.data then
                            local aid=selfAlliance.aid
                            local params={sData.ts,sData.data.basedonatenum,sData.data.basetroops}
                            chatVoApi:sendUpdateMessage(11,params,aid+1)
                        end
                    end
                end
                socketHelper:acrossDonate(1,sureCallback)
            end
            if self.refreshData and self.refreshData.checkBtn then
                local switch=self.refreshData.checkBtn:getSelectedIndex()
                if switch==1 then
                    sureHandler()
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("serverwarteam_gems_donate_sure",{donateGems}),nil,layerNum+1)
                end
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("serverwarteam_gems_donate_sure",{donateGems}),nil,layerNum+1)
            end

        end
    end
    self.refreshData.gemsDonateItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gemsDonateHandler,2,getlocal("serverwarteam_funds_donate_gems"),25)
    local gemsDonateMenu=CCMenu:createWithItem(self.refreshData.gemsDonateItem)
    gemsDonateMenu:setPosition(ccp(150,btnHeight))
    gemsDonateMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(gemsDonateMenu)

    

    --资源捐献
    local function resDonateHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasResNum=0
        if playerVo[resType] then
            hasResNum=playerVo[resType]
        end
        if resNum>hasResNum then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,layerNum+1)
            do return end
        else
            local function sureHandler()
                local function sureCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        playerVo[resType]=playerVo[resType]-resNum
                        if sData.data then
                            serverWarTeamVoApi:setBaseDonateInfo(sData.ts,sData.data.basedonatenum,sData.data.basetroops)
                        end

                        if self and self.refreshData then
                            if self.refreshData.tableView then
                                self.refreshData.tableView:reloadData()
                            end
                            if self.refreshData.descLb then
                                local baseDonateNum=serverWarTeamVoApi:getBaseDonateNum()
                                local baseNum=0
                                for k,v in pairs(serverWarTeamCfg.baseDonateTime) do
                                    if baseDonateNum>=v then
                                        baseNum=baseNum+serverWarTeamCfg.baseDonateNum[k]
                                    end
                                end
                                self.refreshData.descLb:setString(getlocal("serverwarteam_has_base_defenders",{baseNum}))
                            end
                        end
                        if donateGems>playerVoApi:getGems() then
                            gemsLb:setColor(G_ColorRed)
                        end
                        if playerVo[resType] and resNum>playerVo[resType] then
                            resLb:setColor(G_ColorRed)
                        end

                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_donate_success"),30)
                      
                        local cfg=serverWarTeamVoApi:getBaseDonateTimeCfg()
                        if serverWarTeamVoApi:getBaseDonateNum()>=cfg[SizeOfTable(cfg)] then
                            if self.refreshData then
                                if self.refreshData.gemsDonateItem then
                                    self.refreshData.gemsDonateItem:setEnabled(false)
                                end
                                if self.refreshData.resDonateItem then
                                    self.refreshData.resDonateItem:setEnabled(false)
                                end
                            end
                        end

                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance and sData.data then
                            local aid=selfAlliance.aid
                            local params={sData.ts,sData.data.basedonatenum,sData.data.basetroops}
                            chatVoApi:sendUpdateMessage(11,params,aid+1)
                        end
                    end
                end
                socketHelper:acrossDonate(2,sureCallback)
            end
            if self.refreshData and self.refreshData.checkBtn then
                local switch=self.refreshData.checkBtn:getSelectedIndex()
                if switch==1 then
                    sureHandler()
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("serverwarteam_res_donate_success",{resItem.name,resItem.num}),nil,layerNum+1)
                end
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),getlocal("serverwarteam_res_donate_success",{resItem.name,resItem.num}),nil,layerNum+1)
            end

        end
    end
    self.refreshData.resDonateItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",resDonateHandler,2,getlocal("serverwarteam_funds_donate_res",{resItem.name}),25)
    local resDonateMenu=CCMenu:createWithItem(self.refreshData.resDonateItem)
    resDonateMenu:setPosition(ccp(size.width-150,btnHeight))
    resDonateMenu:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(resDonateMenu)
    
    local cfg=serverWarTeamVoApi:getBaseDonateTimeCfg()
    if serverWarTeamVoApi:getBaseDonateNum()>=cfg[SizeOfTable(cfg)] then
        if self.refreshData then
            if self.refreshData.gemsDonateItem then
                self.refreshData.gemsDonateItem:setEnabled(false)
            end
            if self.refreshData.resDonateItem then
                self.refreshData.resDonateItem:setEnabled(false)
            end
        end
    end


    local function operateHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)

    end
    local tabBtn=CCMenu:create()
    local switchSp1 = CCSprite:createWithSpriteFrameName("serverWar_checkUn.png")
    local switchSp2 = CCSprite:createWithSpriteFrameName("serverWar_checkUn.png")
    local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)
    local switchSp3 = CCSprite:createWithSpriteFrameName("serverWar_check.png")
    local switchSp4 = CCSprite:createWithSpriteFrameName("serverWar_check.png")
    local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
    self.refreshData.checkBtn = CCMenuItemToggle:create(menuItemSp1)
    self.refreshData.checkBtn:addSubItem(menuItemSp2)
    self.refreshData.checkBtn:setAnchorPoint(CCPointMake(0.5,0.5))
    -- self.refreshData.checkBtn:setPosition(0,0)
    self.refreshData.checkBtn:registerScriptTapHandler(operateHandler)
    self.refreshData.checkBtn:setSelectedIndex(0)
    tabBtn:addChild(self.refreshData.checkBtn)
    self.refreshData.checkBtn:setTag(11)
    tabBtn:setPosition(ccp(switchSp1:getContentSize().width/2+15+180,50))
    tabBtn:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(tabBtn,2)

    local closeConfimLb=GetAllTTFLabel(getlocal("serverwarteam_close_donate_confim"),G_getLS(22,18),ccp(0,0.5),ccp(switchSp1:getContentSize().width+20+180,50),dialogBg,1,nil,CCSize(bgWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- closeConfimLb=GetAllTTFLabel("啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊",25,ccp(0,0.5),ccp(switchSp1:getContentSize().width+20,50),dialogBg,1,nil,CCSize(bgWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)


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

--dType：nil=跨服战，1=群雄争霸
function smallDialog:initBattleFundsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,dType)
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
        local titleLb=GetTTFLabel(title,G_getLS(40,25))
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    -- local str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local bgWidth=self.bgSize.width
    local bgHeight=self.bgSize.height
    local lbWidth=bgWidth-100
    local currentLb
    local descLb
    local inputStr=""
    local gems=0
    if dType==1 then
        inputStr=getlocal("serverWarLocal_funds_input")
        gems=serverWarLocalVoApi:getFunds()
    else
        inputStr=getlocal("serverwarteam_funds_input")
        gems=serverWarTeamVoApi:getGems()
    end
    local lbTb={
        {inputStr,G_getLS(25,16),ccp(0.5,0.5),ccp(bgWidth/2,bgHeight-140),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
        {getlocal("serverwarteam_funds_current",{gems}),30,ccp(0.5,0.5),ccp(bgWidth/2,bgHeight-220),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {getlocal("serverwarteam_own_gems",{playerVoApi:getGems()}),30,ccp(0.5,0.5),ccp(bgWidth/2,140),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
    }
    -- lbTb={
    --     {str..str,25,ccp(0.5,0.5),ccp(bgWidth/2,bgHeight-140),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
    --     {str,30,ccp(0.5,0.5),ccp(bgWidth/2-20,bgHeight-220),self.bgLayer,1,G_ColorYellowPro,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
    --     {str,30,ccp(0.5,0.5),ccp(bgWidth/2,140),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
    -- }
    for k,v in pairs(lbTb) do
        if k==2 then
            currentLb=GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
        else
            GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
        end
    end


    local inputValue=0
    local inputLabel=GetTTFLabel(inputValue,30)  
    -- local function callBackChangeHandler(fn,eB,str)
    --     if tonumber(str)==nil then
    --         eB:setText(inputValue)
    --     else
    --         if tonumber(str)>=1 and tonumber(str)<=playerVoApi:getGems() then
    --             inputValue=tonumber(str)
    --         else
    --             if tonumber(str)<1 then
    --                 eB:setText(1)
    --                 inputValue=1
    --             end
    --             if tonumber(str)>playerVoApi:getGems() then
    --                 eB:setText(playerVoApi:getGems())
    --                 inputValue=playerVoApi:getGems()
    --             end
    --         end
    --     end
    --     if inputValue then
    --         return inputValue
    --     end
    -- end

    local wSpace=80
    local boxHeight=60
    -- local function cellClick(hd,fn,idx)
    -- end
    -- local inputBox=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),cellClick)
    -- inputBox:setContentSize(CCSizeMake(bgWidth-200-wSpace,boxHeight))
    -- inputBox:setIsSallow(false)
    -- inputBox:setTouchPriority(-(layerNum-1)*20-4)
    -- inputBox:setAnchorPoint(ccp(0.5,0.5))
    -- inputBox:setPosition(ccp(bgWidth/2,bgHeight-290))   
    
    -- inputLabel:setAnchorPoint(ccp(0,0.5))
    -- inputLabel:setPosition(ccp(10+wSpace,inputBox:getContentSize().height/2))

    -- local customEditBox=customEditBox:new()
    -- local length=20
    -- local inputMode=CCEditBox.kEditBoxInputModeUrl
    -- if G_isIOS()==true then
    --     inputMode=CCEditBox.kEditBoxInputModePhoneNumber
    -- end
    -- local inputFlag=nil
    -- customEditBox:init(inputBox,inputLabel,"worldInputBg.png",CCSizeMake(bgWidth-200-wSpace,boxHeight),-(layerNum-1)*20-4,length,callBackChangeHandler,inputFlag,inputMode,nil,nil,nil,ccp(wSpace,0))
    -- dialogBg:addChild(inputBox)

    -- local iconSize=55
    -- local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    -- iconGold:setAnchorPoint(ccp(0.5,0.5))
    -- iconGold:setPosition(ccp(iconSize/2+15,inputBox:getContentSize().height/2))
    -- iconGold:setScale(iconSize/iconGold:getContentSize().width)
    -- inputBox:addChild(iconGold,5)


    local function tthandler()
    
    end
    local function inputHandler(fn,eB,str,type)
        if type==1 then  --检测文本内容变化
            if  str=="" then
                inputValue=0
                inputLabel:setString(inputValue)
                do
                    return
                end
            end
            if tonumber(str)==nil then
                eB:setText(inputValue)
            else
                if tonumber(str)>=1 and tonumber(str)<=playerVoApi:getGems() then
                    inputValue=tonumber(str)
                else
                    if tonumber(str)<1 then
                        eB:setText(1)
                        inputValue=1
                    end
                    if tonumber(str)>playerVoApi:getGems() then
                        eB:setText(playerVoApi:getGems())
                        inputValue=playerVoApi:getGems()
                    end
                end
            end
            inputLabel:setString(inputValue)
        elseif type==2 then --检测文本输入结束
            eB:setVisible(false)
            inputLabel:setVisible(true)
        end
    end
    inputLabel:setAnchorPoint(ccp(0,0.5))
    -- inputLabel:setVisible(false)
    -- inputLabel:setPosition(ccp(bgWidth/2+wSpace,bgHeight-290))
    -- dialogBg:addChild(inputLabel,2)
    
    local box=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler)
    box:setOpacity(0)
    local editBox=CCEditBox:createForLua(CCSize(bgWidth-200-wSpace+20,boxHeight-15),box,nil,nil,inputHandler)

    editBox:setPosition(ccp(bgWidth/2+wSpace,bgHeight-290))
    if G_isIOS()==true then
        editBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    editBox:setVisible(false)
    dialogBg:addChild(editBox,3)
    
    local function tthandler2()
        PlayEffect(audioCfg.mouseClick)
        inputLabel:setVisible(false)
        editBox:setVisible(true)
    end
    local boxBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler2)
    boxBg:setPosition(ccp(bgWidth/2,bgHeight-290))
    boxBg:setContentSize(CCSize(bgWidth-200-wSpace,boxHeight))
    boxBg:setTouchPriority(-(layerNum-1)*20-4)
    dialogBg:addChild(boxBg)

    inputLabel:setPosition(ccp(wSpace,boxBg:getContentSize().height/2))
    boxBg:addChild(inputLabel)


    local iconSize=55
    local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    iconGold:setAnchorPoint(ccp(0.5,0.5))
    iconGold:setPosition(ccp(iconSize/2+15,boxBg:getContentSize().height/2))
    iconGold:setScale(iconSize/iconGold:getContentSize().width)
    boxBg:addChild(iconGold,5)







    local function cellClick()
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
    backSprie:setContentSize(CCSizeMake(lbWidth,130))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(bgWidth/2,180))
    dialogBg:addChild(backSprie)

    local descStr=""
    if dType==1 then
        descStr=getlocal("serverWarLocal_funds_desc")
    else
        descStr=getlocal("serverwarteam_funds_desc")
    end
    local desTv,desLabel = G_LabelTableView(CCSizeMake(lbWidth-10,120),descStr,23,kCCTextAlignmentLeft,G_ColorYellowPro)
    backSprie:addChild(desTv)
    desTv:setPosition(ccp(5,5))
    desTv:setAnchorPoint(ccp(0,0))
    backSprie:setTouchPriority(-(layerNum-1)*20-1)
    desTv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    desTv:setMaxDisToBottomOrTop(100)


    if dType==1 then --群雄争霸
        --注入
        local function injectHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function setBattleInfoHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                    local gems=serverWarLocalVoApi:getFunds()+inputValue
                    serverWarLocalVoApi:setFunds(gems)
                    playerVoApi:setGems(playerVoApi:getGems()-inputValue)
                    if callBack then
                        callBack()
                    end
                    self:close()
                end
            end
            local status=serverWarLocalVoApi:getSetFundsStatus()
            if status==0 then
                if inputValue then
                    if inputValue<=0 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_null"),nil,layerNum+1)
                        do return end
                    end
                    local useGem=inputValue-playerVoApi:getGems()
                    if useGem>0 then
                        GemsNotEnoughDialog(nil,nil,useGem,layerNum+1,inputValue)
                        do return end
                    end
                    -- local aName
                    -- if allianceVoApi:isHasAlliance() then
                    --     local selfAlliance=allianceVoApi:getSelfAlliance()
                    --     if selfAlliance and selfAlliance.name then
                    --         aName=selfAlliance.name
                    --     end
                    -- end
                    serverWarLocalVoApi:setFleetAndFunds(inputValue,nil,nil,nil,setBattleInfoHandler)
                end
            elseif status>=1 and status<=5 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverWarLocal_cannot_set_funds"..status),nil,layerNum+1)
            end
        end
        local injectItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",injectHandler,2,getlocal("serverwarteam_funds_inject"),25)
        local injectMenu=CCMenu:createWithItem(injectItem)
        injectMenu:setPosition(ccp(100,60))
        injectMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(injectMenu)
        if serverWarLocalVoApi:getSetFundsStatus()==0 then
        else
            injectItem:setEnabled(false)
        end

        --提取全部
        local function extractHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function setBattleInfoHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local leftFunds=sData.data.salaries or 0
                    serverWarLocalVoApi:setFunds(0)
                    playerVoApi:setGems(playerVoApi:getGems()+leftFunds)
                    playerVoApi:setServerWarLocalUsegems(0)
                    if callBack then
                        callBack()
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_extract_success",{leftFunds}),30)
                    self:close()
                end
            end
            
            local gems=serverWarLocalVoApi:getFunds()
            if gems<=0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_extract_null"),nil,layerNum+1)
                do return end
            end
            if gems>0 then
                local function onConfirm()
                    local setFundsStatus=serverWarLocalVoApi:getSetFundsStatus()
                    if (setFundsStatus and (setFundsStatus==0 or setFundsStatus==4)) then
                        socketHelper:areateamwarTakegems(gems,setBattleInfoHandler)
                    else
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverWarLocal_cannot_set_funds"..setFundsStatus),nil,layerNum+1)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_extract_num"),nil,layerNum+1)
            end
        end
        local extractItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",extractHandler,2,getlocal("serverwarteam_funds_extract"),25)
        local extractMenu=CCMenu:createWithItem(extractItem)
        extractMenu:setPosition(ccp(self.bgSize.width/2,60))
        extractMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(extractMenu)
        local setFundsStatus=serverWarLocalVoApi:getSetFundsStatus()
        local gems=serverWarLocalVoApi:getFunds()
        if gems and gems>0 and (setFundsStatus and (setFundsStatus==0 or setFundsStatus==4)) then
        else
            extractItem:setEnabled(false)
        end
    else
        --注入
        local function injectHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function setBattleInfoHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local gems=serverWarTeamVoApi:getGems()+inputValue
                    serverWarTeamVoApi:setGems(gems)
                    playerVoApi:setGems(playerVoApi:getGems()-inputValue)
                    if callBack then
                        callBack()
                    end
                    self:close()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                end
            end
            local status=serverWarTeamVoApi:getSetFleetStatus()
            if status==0 then
                if inputValue then
                    if inputValue<=0 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_null"),nil,layerNum+1)
                        do return end
                    end
                    local useGem=inputValue-playerVoApi:getGems()
                    if useGem>0 then
                        GemsNotEnoughDialog(nil,nil,useGem,self.layerNum+1,inputValue)
                        do return end
                    end
                    local aName
                    if allianceVoApi:isHasAlliance() then
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance and selfAlliance.name then
                            aName=selfAlliance.name
                        end
                    end
                    socketHelper:acrossSetinfo(inputValue,nil,nil,aName,nil,setBattleInfoHandler)
                end
            elseif (status>=1 and status<=5) or (status>=7 and status<=8) then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwar_cannot_set_fleet"..status),nil,layerNum+1)
            end
        end
        local injectItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",injectHandler,2,getlocal("serverwarteam_funds_inject"),25)
        local injectMenu=CCMenu:createWithItem(injectItem)
        injectMenu:setPosition(ccp(100,60))
        injectMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(injectMenu)
        if serverWarTeamVoApi:canSetFleet()==true then
        else
            injectItem:setEnabled(false)
        end


        --提取全部
        local function extractHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function setBattleInfoHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    
                    local gems=serverWarTeamVoApi:getGems()
                    serverWarTeamVoApi:setGems(0)
                    playerVoApi:setGems(playerVoApi:getGems()+gems)
                    if callBack then
                        callBack()
                    end
                    local leftFunds=sData.data.salaries or 0
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_extract_success",{leftFunds}),30)
                    self:close()
                end
            end
            local gems=serverWarTeamVoApi:getGems()
            if gems<=0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_extract_null"),nil,layerNum+1)
                do return end
            end
            if gems>0 then
                local function onConfirm()
                    socketHelper:acrossTakegems(setBattleInfoHandler)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("serverwarteam_funds_extract_num"),nil,layerNum+1)
            end
        end
        local extractItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",extractHandler,2,getlocal("serverwarteam_funds_extract"),25)
        local extractMenu=CCMenu:createWithItem(extractItem)
        extractMenu:setPosition(ccp(self.bgSize.width/2,60))
        extractMenu:setTouchPriority(-(layerNum-1)*20-2)
        dialogBg:addChild(extractMenu)
        local setFleetStatus=serverWarTeamVoApi:getSetFleetStatus()
        local gems=serverWarTeamVoApi:getGems()
        if gems and gems>0 and (setFleetStatus and setFleetStatus==0 or setFleetStatus==4 or setFleetStatus==6) then
        else
            extractItem:setEnabled(false)
        end
    end

    --充值
    local function rechargeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        vipVoApi:showRechargeDialog(layerNum+1)

        if callBack then
            callBack()
        end
        self:close()
    end
    local rechargeItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeHandler,2,getlocal("recharge"),25)
    local rechargeMenu=CCMenu:createWithItem(rechargeItem)
    rechargeMenu:setPosition(ccp(size.width-100,60))
    rechargeMenu:setTouchPriority(-(layerNum-1)*20-2)
    dialogBg:addChild(rechargeMenu)
    

    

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

function smallDialog:initTeamServerWarResultDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,data,callback)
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
        if(callback)then
            callback()
        end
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

    local wSpace=20
    local cellWidth=self.bgSize.width
    local cellHeight=self.bgSize.height
    local roundIndex=serverWarTeamVoApi:getCurrentRoundIndex()
    local battleID=serverWarTeamVoApi:getBattleID(roundIndex)
    local time=base.serverTime

    local alliance1=data.alliance[1]
    local alliance2=data.alliance[2]
    local winnerID=data.winnerID

    -- local str="啊啊啊啊啊啊啊啊啊啊啊啊啊"

    local server1=""
    local server2=""
    local name1=""
    local name2=""
    local target=""
    if alliance1 then
        server1="【"..alliance1.serverName.."】"
        name1=alliance1.name
    end
    if alliance2 then
        server2="【"..alliance2.serverName.."】"
        name2=alliance2.name
    end

    -- server1=str
    -- server2=str
    -- name1=str
    -- name2=str
    -- target=str
    

    local canReward=false
    local isReward=false 

    local lbSize=22
    if G_getCurChoseLanguage()=="ru" then
        lbSize=16
    end
    local function touch()
    end

    local spHeight=150
    local pHeight=cellHeight-100-spHeight/2
    local spWidth=cellWidth/2-wSpace
    

    local function showRecordHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if(callback)then
            callback()
        end
        self:close()
        serverWarTeamVoApi:showRecordDialog(layerNum,roundIndex,battleID)
    end
    local recordItem=GetButtonItem("serverWar_result_btn.png","serverWar_result_btn_down.png","serverWar_result_btn_down.png",showRecordHandler,2,nil,nil)
    local recordMenu=CCMenu:createWithItem(recordItem)
    recordMenu:setPosition(ccp(cellWidth/2,pHeight))
    recordMenu:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:addChild(recordMenu,3)

    local leftPosX=self.bgSize.width/4
    local hSpace=40
    local lbWid=self.bgSize.width/2-wSpace-20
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
    self.bgLayer:addChild(winnerBgSp,1)
    local winLb=GetTTFLabel(getlocal("fight_content_result_win"),lbSize)
    self.bgLayer:addChild(winLb,2)

    local loserBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("loserBg.png",capInSet,cellClick)
    loserBgSp:setContentSize(CCSizeMake(spWidth,spHeight))
    loserBgSp:ignoreAnchorPointForPosition(false)
    loserBgSp:setAnchorPoint(ccp(0.5,0.5))
    -- loserBgSp:setPosition(cellWidth/2,pHeight)
    loserBgSp:setIsSallow(false)
    loserBgSp:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:addChild(loserBgSp,1)
    local loseLb=GetTTFLabel(getlocal("fight_content_result_defeat"),lbSize)
    self.bgLayer:addChild(loseLb,2)

    local isLeftWin=false
    if winnerID and alliance1 and alliance1.id and  winnerID==alliance1.id then
        isLeftWin=true
    end
    if isLeftWin==true then
        -- winnerBgSp:setAnchorPoint(ccp(1,0.5))
        -- loserBgSp:setAnchorPoint(ccp(0,0.5))
        winnerBgSp:setPosition(cellWidth/2-spWidth/2,pHeight)
        loserBgSp:setPosition(cellWidth/2+spWidth/2,pHeight)
        loserBgSp:setRotation(180)

        winLb:setPosition(ccp(leftPosX,pHeight+hSpace))
        loseLb:setPosition(ccp(self.bgSize.width-leftPosX,pHeight+hSpace))
    else
        -- winnerBgSp:setAnchorPoint(ccp(0,0.5))
        -- loserBgSp:setAnchorPoint(ccp(1,0.5))
        loserBgSp:setPosition(cellWidth/2-spWidth/2,pHeight)
        winnerBgSp:setPosition(cellWidth/2+spWidth/2,pHeight)
        winnerBgSp:setRotation(180)

        winLb:setPosition(ccp(self.bgSize.width-leftPosX,pHeight+hSpace))
        loseLb:setPosition(ccp(leftPosX,pHeight+hSpace))
    end

    local redFlageSp=CCSprite:createWithSpriteFrameName("IconWarRedFlage.png")
    redFlageSp:setPosition(55,pHeight+45)
    self.bgLayer:addChild(redFlageSp)
    local blueFlageSp=CCSprite:createWithSpriteFrameName("IconWarBlueFlage.png")
    blueFlageSp:setPosition(cellWidth-55,pHeight+45)
    self.bgLayer:addChild(blueFlageSp)
    blueFlageSp:setFlipX(true)


    local lbTb={
        {server1,lbSize,ccp(0.5,0.5),ccp(leftPosX,pHeight),self.bgLayer,1,G_ColorYellowPro},
        {server2,lbSize,ccp(0.5,0.5),ccp(self.bgSize.width-leftPosX,pHeight),self.bgLayer,1,G_ColorYellowPro},
        {name1,lbSize,ccp(0.5,0.5),ccp(leftPosX,pHeight-hSpace),self.bgLayer,1,G_ColorYellowPro},
        {name2,lbSize,ccp(0.5,0.5),ccp(self.bgSize.width-leftPosX,pHeight-hSpace),self.bgLayer,1,G_ColorYellowPro},
    }
    for k,v in pairs(lbTb) do
        GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
    end


    local point1=data.points[1]
    local point2=data.points[2]
    local destory1=data.kills[1]
    local destory2=data.kills[2]
    local memNum1=data.personNum[1]
    local memNum2=data.personNum[2]
    local myPoint=data.myPoint
   
    local lbHeight=50
    local hLbSpace=60
    local lbPosX=20
    local lbPosX1=250
    local lbPosX2=400
    local lbWidth=200
    
    local lbTab={
        {getlocal("serverwarteam_totle_point"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace*3),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
        {point1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace*3),self.bgLayer,1,G_ColorGreen},
        {point2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace*3),self.bgLayer,1,G_ColorGreen},
        {getlocal("serverwarteam_member_num"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace*2),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
        {memNum1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace*2),self.bgLayer,1,G_ColorGreen},
        {memNum2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace*2),self.bgLayer,1,G_ColorGreen},
        {getlocal("serverwarteam_totle_destory"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter},
        {destory1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace),self.bgLayer,1,G_ColorGreen},
        {destory2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace),self.bgLayer,1,G_ColorGreen},
        {getlocal("serverwarteam_my_point",{myPoint}),lbSize,ccp(0.5,0.5),ccp(self.bgSize.width/2,lbHeight),self.bgLayer,1,G_ColorYellowPro,CCSize(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
    }
    for k,v in pairs(lbTab) do
        -- v[1]=str
        GetAllTTFLabel(v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10],v[11])
    end

    -- local totlePointLb=GetAllTTFLabel(getlocal("serverwarteam_totle_point"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace*3),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- local pointLb1=GetAllTTFLabel(point1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace*3),self.bgLayer,1,G_ColorGreen)
    -- local pointLb2=GetAllTTFLabel(point2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace*3),self.bgLayer,1,G_ColorGreen)

    -- local memberNumLb=GetAllTTFLabel(getlocal("serverwarteam_member_num"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace*2),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- local memNumLb1=GetAllTTFLabel(memNum1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace*2),self.bgLayer,1,G_ColorGreen)
    -- local memNumLb2=GetAllTTFLabel(memNum2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace*2),self.bgLayer,1,G_ColorGreen)

    -- local destoryNumLb=GetAllTTFLabel(getlocal("serverwarteam_totle_destory"),lbSize,ccp(0,0.5),ccp(lbPosX,lbHeight+hLbSpace),self.bgLayer,1,nil,CCSize(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- local destoryLb1=GetAllTTFLabel(destory1,lbSize,ccp(0,0.5),ccp(lbPosX1,lbHeight+hLbSpace),self.bgLayer,1,G_ColorGreen)
    -- local destoryLb2=GetAllTTFLabel(destory2,lbSize,ccp(0,0.5),ccp(lbPosX2,lbHeight+hLbSpace),self.bgLayer,1,G_ColorGreen)

    -- local myPointLb=GetAllTTFLabel(getlocal("serverwarteam_my_point",{myPoint}),lbSize,ccp(0.5,0.5),ccp(self.bgSize.width/2,lbHeight),self.bgLayer,1,G_ColorYellowPro,CCSize(self.bgSize.width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)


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

function smallDialog:initTeamSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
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
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-40,self.bgSize.height-40))
    self.bgLayer:addChild(self.closeBtn,2)
    
    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-22.5))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    self.type="teamSendFlowerInfoDialog"
    self.refreshData={}
    -- self.refreshData.timeTb={}
    -- self.refreshData.label={}

    base:addNeedRefresh(self)

    local betList=serverWarTeamVoApi:getBetList()
    local num=0
    if betList and SizeOfTable(betList)>0 then
        num=SizeOfTable(betList)
    end
    if num==0 then
        local noFlowerLb=GetTTFLabelWrap(getlocal("serverwar_no_flower"),30,CCSize(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noFlowerLb:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(noFlowerLb,1)
        noFlowerLb:setColor(G_ColorYellowPro)
    else
        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                local cellNum=0
                local betList=serverWarTeamVoApi:getBetList()
                if betList and SizeOfTable(betList)>0 then
                    cellNum=SizeOfTable(betList)
                end
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                local cellWidth=self.bgSize.width-0
                local cellHeight=250
                local tmpSize=CCSizeMake(cellWidth,cellHeight)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellWidth=self.bgSize.width-0
                local cellHeight=250

                local betList=serverWarTeamVoApi:getBetList()
                local list={}
                for k,v in pairs(betList) do
                    if v then
                        table.insert(list,v)
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.roundID and b.roundID then
                        return tonumber(a.roundID)>tonumber(b.roundID)
                    end
                end
                table.sort(list,sortFunc)
                local betVo=list[idx+1]   
                local roundID=betVo.roundID    --献花的轮次ID
                local battleID=betVo.battleID  --献花的场次ID
                local allianceID=betVo.allianceID  --投注的选手ID
                local times=betVo.times        --投注的次数
                local hasGet=betVo.hasGet      --是否已经领取
                local battleVo=serverWarTeamVoApi:getBattleVoByID(roundID,battleID)

                if battleVo==nil then
                    do return cell end
                end

                local isWin
                if allianceID and battleVo.winnerID and allianceID==battleVo.winnerID then
                    isWin=true
                else
                    isWin=false
                end

                local time=serverWarTeamVoApi:getOutBattleTime(roundID,battleID)
                -- local endTime=time+(serverWarTeamCfg.warTime)
                -- self.refreshData.timeTb[idx+1]=endTime

                local flowerNum=serverWarTeamVoApi:getSendFlowerNum(roundID,times) or 0
                local point=serverWarTeamVoApi:getSendFlowerNum(roundID,times,true,isWin) or 0
                local allianceVo=serverWarTeamVoApi:getTeam(allianceID)

                local battleVo=serverWarTeamVoApi:getBattleVoByID(roundID,battleID)
                local alliance1,alliance2=serverWarTeamVoApi:getRedAndBlueAlliance(battleVo)
                local battleStatus=serverWarTeamVoApi:getOutBattleStatus(roundID,battleID)

                local server1=""
                local server2=""
                local name1=""
                local name2=""
                local target=""
                if alliance1 then
                    server1="【"..alliance1.serverName.."】"
                    name1=alliance1.name
                end
                if alliance2 then
                    server2="【"..alliance2.serverName.."】"
                    name2=alliance2.name
                end
                if allianceVo then
                    target=allianceVo.name
                end

                local warStatus=serverWarTeamVoApi:checkStatus()
                if warStatus<20 then
                    status=0 --等待中
                elseif warStatus==20 then
                    if battleStatus<20 then
                        status=0 --等待中
                    elseif battleStatus==20 then
                        status=1 --正在进行
                    elseif battleStatus>20 then
                        status=2 --结束
                    end
                elseif warStatus>20 then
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
                local function touch()
                end
                local bgSprie
                if canReward==true and isReward==false then
                    bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_logTitleBg2.png",CCRect(20, 20, 1, 1),touch)
                else
                    bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_logTitleBg2.png",CCRect(20, 20, 1, 1),touch)
                end
                bgSprie:setContentSize(CCSizeMake(cellWidth-20,cellHeight-10))
                bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                bgSprie:setIsSallow(false)
                bgSprie:setTouchPriority(-(layerNum-1)*20-2)
                bgSprie:setOpacity(100)
                cell:addChild(bgSprie,1)

                local bg2 = LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_logTitleBg2.png",CCRect(20, 20, 1, 1),touch)
                bg2:setContentSize(CCSizeMake(cellWidth-20,115))
                bg2:setPosition(ccp(cellWidth/2,cellHeight/2+30))
                cell:addChild(bg2,1)

                local tStr=G_getDataTimeStr(time)
                local roundStr=getlocal("serverwarteam_send_flower_round",{tStr,roundID})

                -- roundStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local roundLable = GetTTFLabelWrap(roundStr,20,CCSize(cellWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                roundLable:setAnchorPoint(ccp(0,0.5))
                roundLable:setPosition(ccp(20,cellHeight-20))
                cell:addChild(roundLable,1)
                roundLable:setColor(G_ColorYellowPro)

                local pHeight=cellHeight-100
                local spWidth=110
                local spHeight=60
                if status==2 then
                    local vsSp = G_addSp(cell, ccp(cellWidth/2,pHeight), "serverWar_vsBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})	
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

                            self:close()
                            serverWarTeamVoApi:showRecordDialog(layerNum,roundID,battleID)
                        end
                    end
                    local replayItem=GetButtonItem("serverWar_resultBtn2.png","serverWar_resultBtn2.png","serverWar_resultBtn2.png",replayHandler,2,nil,nil)
                    local replayMenu=CCMenu:createWithItem(replayItem)
                    replayMenu:setPosition(ccp(cellWidth/2,pHeight))
                    replayMenu:setTouchPriority(-(layerNum-1)*20-2)
                    cell:addChild(replayMenu,3)

                    -- local rect = CCRect(0, 0, 37, 36)
                    -- local capInSet = CCRect(15, 15, 10, 10)
                    -- local function cellClick(hd,fn,idx)
                    -- end
                    -- local winnerBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("winnerBg.png",capInSet,cellClick)
                    -- winnerBgSp:setContentSize(CCSizeMake(spWidth,spHeight))
                    -- winnerBgSp:ignoreAnchorPointForPosition(false)
                    -- winnerBgSp:setAnchorPoint(ccp(0.5,0.5))
                    -- -- winnerBgSp:setPosition(cellWidth/2,pHeight)
                    -- winnerBgSp:setIsSallow(false)
                    -- winnerBgSp:setTouchPriority(-(layerNum-1)*20-1)
                    -- cell:addChild(winnerBgSp,1)
                    local winLb=GetTTFLabel(getlocal("fight_content_result_win"),lbSize)
                    cell:addChild(winLb,2)

                    -- local loserBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("loserBg.png",capInSet,cellClick)
                    -- loserBgSp:setContentSize(CCSizeMake(spWidth,spHeight))
                    -- loserBgSp:ignoreAnchorPointForPosition(false)
                    -- loserBgSp:setAnchorPoint(ccp(0.5,0.5))
                    -- -- loserBgSp:setPosition(cellWidth/2,pHeight)
                    -- loserBgSp:setIsSallow(false)
                    -- loserBgSp:setTouchPriority(-(layerNum-1)*20-1)
                    -- cell:addChild(loserBgSp,1)
                    local loseLb=GetTTFLabel(getlocal("fight_content_result_defeat"),lbSize)
                    cell:addChild(loseLb,2)

                    local isLeftWin=false
                    if alliance1.id==battleVo.winnerID then
                        isLeftWin=true
                    end
                    if isLeftWin==true then
                        vsSp:setFlipX(true)

                        winLb:setPosition(ccp(cellWidth/2-70,pHeight))
                        loseLb:setPosition(ccp(cellWidth/2+70,pHeight))
                    else
                        vsSp:setFlipX(false)

                        winLb:setPosition(ccp(cellWidth/2+70,pHeight))
                        loseLb:setPosition(ccp(cellWidth/2-70,pHeight))
                    end
                elseif status==1 then
                    -- local cdTime=endTime-base.serverTime
                    -- if cdTime<0 then
                    --     cdTime=0
                    -- end
                    -- local resultStr=getlocal("serverwar_result")..GetTimeStr(cdTime)
                    -- local resultLb=GetTTFLabel(resultStr,lbSize)
                    -- resultLb:setPosition(ccp(cellWidth/2,pHeight+25))
                    -- cell:addChild(resultLb,1)
                    -- resultLb:setColor(G_ColorYellowPro)
                    -- self.refreshData.label[idx+1]=resultLb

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
                    G_addSp(cell, ccp(cellWidth/2,pHeight), "serverWar_fBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})	

                    local function cellClick(hd,fn,idx)
                    end
                    local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("mainChatBgTo.png",CCRect(10,10,5,5),cellClick)
                    lbBg:setContentSize(CCSizeMake(spWidth*2,50))
                    lbBg:ignoreAnchorPointForPosition(false)
                    lbBg:setAnchorPoint(ccp(0.5,0.5))
                    lbBg:setPosition(ccp(cellWidth/2,pHeight-5))
                    lbBg:setIsSallow(false)
                    lbBg:setTouchPriority(-(layerNum-1)*20-1)
                    lbBg:setScaleY(0.3)
                    cell:addChild(lbBg,1)
                    local statusStr=getlocal("serverwar_waiting")..getlocal("serverwar_dot")
                    local statusLb=GetTTFLabel(statusStr,lbSize)
                    statusLb:setPosition(ccp(cellWidth/2,pHeight+22))
                    cell:addChild(statusLb,1)
                end


                -- server1="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                -- server2="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local wSpace=75
                local hSpace=0

                G_addSp(cell, ccp(wSpace,pHeight+hSpace), "serverWar_fBg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.9})	
                G_addSp(cell, ccp(cellWidth-wSpace,pHeight+hSpace), "serverWar_fBg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.9})	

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
                
                local lbHeight=50
                local hLbSpace=25
                local lbPosX = 20
                local sendFlowerLb=GetTTFLabel(getlocal("serverwar_send_flower"),lbSize)
                sendFlowerLb:setAnchorPoint(ccp(0,0.5))
                sendFlowerLb:setPosition(ccp(lbPosX,lbHeight+hLbSpace))
                cell:addChild(sendFlowerLb,1)
                local flowerNumLb=GetTTFLabel(flowerNum,lbSize)
                flowerNumLb:setAnchorPoint(ccp(0,0.5))
                flowerNumLb:setPosition(ccp(lbPosX + sendFlowerLb:getContentSize().width+0,lbHeight+hLbSpace))
                cell:addChild(flowerNumLb,1)
                flowerNumLb:setColor(G_ColorGreen)

                local sendToLb=GetTTFLabel(getlocal("serverwar_send_to"),lbSize)
                sendToLb:setAnchorPoint(ccp(0,0.5))
                sendToLb:setPosition(ccp(lbPosX,lbHeight))
                cell:addChild(sendToLb,1)
                local targetLb=GetTTFLabel(target,lbSize)
                targetLb:setAnchorPoint(ccp(0,0.5))
                targetLb:setPosition(ccp(lbPosX + sendToLb:getContentSize().width+0,lbHeight))
                cell:addChild(targetLb,1)
                targetLb:setColor(G_ColorGreen)

                local getPointLb=GetTTFLabel(getlocal("serverwar_get_point"),lbSize)
                getPointLb:setAnchorPoint(ccp(0,0.5))
                getPointLb:setPosition(ccp(lbPosX,lbHeight-hLbSpace))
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
                pointLb:setPosition(ccp(lbPosX + getPointLb:getContentSize().width+0,lbHeight-hLbSpace))
                cell:addChild(pointLb,1)
                pointLb:setColor(G_ColorGreen)

                if isReward==true then
                    local hadRewardLable = GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    hadRewardLable:setAnchorPoint(ccp(0.5,0.5))
                    hadRewardLable:setPosition(ccp(cellWidth-75,lbHeight))
                    cell:addChild(hadRewardLable,1)
                    hadRewardLable:setColor(G_ColorGreen)
                elseif canReward==true then
                    local function rewardHandler1()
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
                                    serverWarTeamVoApi:betReward(roundID,point)
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_reward_point",{point}),30)
                                    if rewardHandler then
                                        rewardHandler()
                                    end
                                    
                                    if self and self.refreshData and self.refreshData.tableView then
                                        -- self.refreshData.timeTb=nil
                                        -- self.refreshData.label=nil
                                        -- self.refreshData.timeTb={}
                                        -- self.refreshData.label={}
                                        local recordPoint = self.refreshData.tableView:getRecordPoint()
                                        self.refreshData.tableView:reloadData()
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    end
                                end
                            end
                            local matchId=serverWarTeamVoApi:getServerWarId()
                            local detailId=serverWarTeamVoApi:getConnectId(matchId,2,roundID,battleID)
                            socketHelper:acrossGetbetreward(matchId,detailId,callback1)
                        end
                    end
                    local rewardItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rewardHandler1,2,getlocal("activity_continueRecharge_reward"),25)
                    rewardItem:setScale(0.8)
                    local rewardMenu=CCMenu:createWithItem(rewardItem)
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
        local cellWidth=self.bgLayer:getContentSize().width-0
        local hd= LuaEventHandler:createHandler(tvCallBack)
        self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-150),nil)
        self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.refreshData.tableView:setPosition(ccp(0,100))
        self.bgLayer:addChild(self.refreshData.tableView,2)
        self.refreshData.tableView:setMaxDisToBottomOrTop(120)

        self:addForbidSp(self.bgLayer,size,layerNum)
    end

    if serverWarTeamVoApi:checkStatus()<30 then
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
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 22
        end
        local sendFlowerItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sendFlowerHandler,2,getlocal("serverwar_go_send_flower"),fontSize)
        local sendFlowerMenu=CCMenu:createWithItem(sendFlowerItem);
        sendFlowerMenu:setPosition(ccp(dialogBg:getContentSize().width/2,60))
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


--isPublic 是否是公用版本
function smallDialog:showUsePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
    local sd=smallDialog:new()
    local dialog=sd:initUsePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
    return sd
end
function smallDialog:initUsePropsDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,pid,callback,maxNum,isPublic,tipStr,oneCost,btnLab,showItem)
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

    if (pid and propCfg[pid]) or showItem then
        local id=tonumber(pid) or tonumber(RemoveFirstChar(pid))
        local num=bagVoApi:getItemNumId(id)
        if isPublic then
            self.maxNum=maxNum
            num=maxNum
        end
        
        local itemData={p={}}
        itemData.p[pid]=num
        local itemTb=FormatItem(itemData,false)
        local item=itemTb[1]
        if maxNum and maxNum > 0 and maxNum < num then
          self.maxNum=maxNum
        else
          self.maxNum=num
        end

        if showItem then
          item=showItem
        end
        
        if item then
            local sprite
            if showItem then
              sprite=G_getItemIcon(item,100,false,layerNum)
            else
              sprite=bagVoApi:getItemIcon(pid)
            end
            if sprite then
                sprite:setAnchorPoint(ccp(0.5,0.5))
                sprite:setPosition(75,size.height-160)
                dialogBg:addChild(sprite,2)
            end

            local fontSizes=30
            if G_isLongLanguage()==true then
              fontSizes=25
            end
            local nameLb=GetTTFLabelWrap(item.name,G_t4,CCSize(self.bgSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(25,size.height-65))
            dialogBg:addChild(nameLb,1)
            -- nameLb:setColor(G_ColorGreen)
            
            local descLb=GetTTFLabelWrap(getlocal(item.desc),G_t6,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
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
            self.numLb=GetTTFLabel(getlocal("scheduleChapter",{self.useNum,self.maxNum}),G_t5)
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
            local btnStr=btnLab or getlocal("use")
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



function smallDialog:showCheckPointDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,sid,isElite,equipId,detailTb)
      local sd=smallDialog:new()
      local dialog=sd:initCheckPointDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,sid,isElite,equipId,detailTb)
      return sd
end
function smallDialog:initCheckPointDetailDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,sid,isElite,equipId,detailTb)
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

    

    local chapterDetail
    if detailTb then
      chapterDetail = detailTb
    else
      -- 是否为精英关卡
      if equipId then
          chapterDetail=heroEquipChallengeVoApi:getChapterDetail(equipId)
      elseif isElite==nil then
          chapterDetail=checkPointVoApi:getChapterDetail(sid)
      else
          chapterDetail=elitePointVoApi:getChapterDetail(sid)
      end
    end

    if chapterDetail~=nil then
        local reward=chapterDetail.reward or {}
        local pool=chapterDetail.pool or {}
        local tank=chapterDetail.tank or {}

        self.refreshData={}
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
                    titleLabel=GetTTFLabel(getlocal("checkPointReward"),30)
                elseif idx==1 then
                    titleLabel=GetTTFLabel(getlocal("check_point_drop_detail"),30)
                else
                    titleLabel=GetTTFLabel(getlocal("alliance_challenge_enemy_info"),30)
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
                        local num=v.num or "0"
                        if icon then
                            icon:setPosition(ccp(posX,posY))
                            cell:addChild(icon,2)

                            local str=(name)
                            if idx~=1 then
                                str=str.."("..num..")"
                            end
                            -- str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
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
        self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-190),nil)
        self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.refreshData.tableView:setPosition(ccp(10,100))
        self.bgLayer:addChild(self.refreshData.tableView,2)
        self.refreshData.tableView:setMaxDisToBottomOrTop(120)

        self:addForbidSp(self.bgLayer,size,layerNum)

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


function smallDialog:initServerWarRankDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,serverWarRank)
    self.isTouch=true
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local wrIcon=nil
    if serverWarRank and serverWarRank>0 and serverWarPersonalVoApi then
        local icon,sType,cfg=serverWarPersonalVoApi:getRankIcon(serverWarRank)
        if icon and cfg then
            wrIcon=CCSprite:createWithSpriteFrameName(icon)
            if wrIcon then
                wrIcon:setPosition(ccp(wrIcon:getContentSize().width/2+25,size.height/2))
                self.bgLayer:addChild(wrIcon,2)
            end
            local lbWidth=130
            local titleLb=GetTTFLabelWrap(getlocal(cfg.title),30,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            titleLb:setAnchorPoint(ccp(0,0))
            titleLb:setPosition(ccp(lbWidth,size.height/2+10))
            dialogBg:addChild(titleLb,1)
            titleLb:setColor(G_ColorYellowPro)
            
            local descLb=GetTTFLabelWrap(getlocal(cfg.desc),25,CCSize(self.bgSize.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(lbWidth,size.height/2-10))
            dialogBg:addChild(descLb,1)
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

function smallDialog:initSendFlowerInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callback,rewardHandler)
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
        local titleSize=40
        if G_getCurChoseLanguage()=="ru" then
            titleSize=30
        end
        local titleLb=GetTTFLabel(title,titleSize)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    self.type="sendFlowerInfoDialog"
    self.refreshData={}
    self.refreshData.timeTb={}
    self.refreshData.label={}

    base:addNeedRefresh(self)

    local betList=serverWarPersonalVoApi:getBetList()
    local betNum=0
    if betList and SizeOfTable(betList)>0 then
        for k,v in pairs(betList) do 
            betNum = betNum + SizeOfTable(v)
        end
    end
    if betNum==0 then
        local noFlowerLb=GetTTFLabelWrap(getlocal("serverwar_no_flower"),30,CCSize(self.bgSize.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noFlowerLb:setPosition(getCenterPoint(dialogBg))
        dialogBg:addChild(noFlowerLb,1)
        noFlowerLb:setColor(G_ColorYellowPro)
    else
        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                -- local cellNum=0
                -- local betList=serverWarPersonalVoApi:getBetList()
                -- if betList and SizeOfTable(betList)>0 then
                --     cellNum=SizeOfTable(betList)
                -- end
                return betNum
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

                local betList=serverWarPersonalVoApi:getBetList()
                local list={}
                for k,v in pairs(betList) do
                    for kk,vv in pairs(v) do
                        if vv then
                            table.insert(list,vv)
                        end
                    end
                end
                -- 映射
                local map={a=1,b=2,c=3,d=4,e=5,f=6,g=7,h=8,i=9,j=10,k=11,l=12,m=13,n=14,o=15,p=16}
                local function sortFunc(a,b)
                    if a and b and a.roundID and b.roundID then
                        if a.roundID==b.roundID then
                            return map[a.battleID]<map[b.battleID]
                        else
                            return tonumber(a.roundID)>tonumber(b.roundID)
                        end
                    end
                end
                table.sort(list,sortFunc)
                local betVo=list[idx+1]   
                local roundID=betVo.roundID    --献花的轮次ID
                local groupID=betVo.groupID    --给胜者组献花是1, 给败者组献花是2
                local battleID=betVo.battleID  --献花的场次ID
                local newBattleID = serverWarPersonalVoApi:convertBattleID(groupID,battleID) -- 转换之后的battleID 胜组是abcd 敗组是efgh
                local playerID=betVo.playerID  --投注的选手ID
                local times=betVo.times        --投注的次数
                local hasGet=betVo.hasGet      --是否已经领取
                local battleVo=serverWarPersonalVoApi:getBattleData(roundID,groupID,battleID)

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

                local timeList=serverWarPersonalVoApi:getBattleTimeList()
                local time=timeList[roundID+1]
                local endTime=time+(serverWarPersonalCfg.battleTime*3)
                self.refreshData.timeTb[idx+1]=endTime

                local flowerNum=serverWarPersonalVoApi:getSendFlowerNum(roundID,times) or 0
                local point=serverWarPersonalVoApi:getSendFlowerNum(roundID,times,true,isWin) or 0
                local playerVo=serverWarPersonalVoApi:getPlayer(playerID)

                local server1=""
                local server2=""
                local name1=""
                local name2=""
                local target=""
                if battleVo then
                    server1="【"..battleVo.player1.serverName.."】"
                    server2="【"..battleVo.player2.serverName.."】"
                    name1=battleVo.player1.name
                    name2=battleVo.player2.name
                end
                if playerVo then
                    target=playerVo.name
                end

                local roundStatus=serverWarPersonalVoApi:getRoundStatus(roundID)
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
                local roundStr
                if roundID==0 then
                    roundStr=getlocal("serverwar_send_flower_round1",{tStr})
                else
                    roundStr=getlocal("serverwar_send_flower_round2",{tStr,roundID})
                end
                if newBattleID then
                    roundStr = roundStr..getlocal("serverwar_groupName"..map[newBattleID])
                end
                -- roundStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
                local roundLable = GetTTFLabelWrap(roundStr,22,CCSize(cellWidth-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                roundLable:setAnchorPoint(ccp(0,0.5))
                roundLable:setPosition(ccp(10,cellHeight-35))
                cell:addChild(roundLable,1)
                roundLable:setColor(G_ColorYellowPro)

                local lineSp1=CCSprite:createWithSpriteFrameName("battle_result_line.png")
                lineSp1:setAnchorPoint(ccp(0.5,0.5))
                lineSp1:setScaleX((cellWidth-50)/lineSp1:getContentSize().width)
                lineSp1:setPosition(ccp(cellWidth/2,cellHeight-58))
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
                                    serverWarPersonalVoApi:showBattleDialog(battleVo,roundID,layerNum+1)
                                end
                            end
                            serverWarPersonalVoApi:getScheduleInfo(callback)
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

                local lineSp2=CCSprite:createWithSpriteFrameName("battle_result_line.png")
                lineSp2:setAnchorPoint(ccp(0.5,0.5))
                lineSp2:setScaleX((cellWidth-50)/lineSp2:getContentSize().width)
                lineSp2:setPosition(ccp(cellWidth/2,cellHeight-152))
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


                if isReward==true then
                    local hadRewardLable = GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSize(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    hadRewardLable:setAnchorPoint(ccp(0.5,0.5))
                    hadRewardLable:setPosition(ccp(cellWidth-75,lbHeight))
                    cell:addChild(hadRewardLable,1)
                    hadRewardLable:setColor(G_ColorGreen)
                elseif canReward==true then
                    local function rewardHandler()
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
                                    serverWarPersonalVoApi:betReward(roundID,newBattleID,point)
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_reward_point",{point}),30)
                                    if rewardHandler then
                                        rewardHandler()
                                    end
                                    
                                    if self and self.refreshData and self.refreshData.tableView then
                                        self.refreshData.timeTb=nil
                                        self.refreshData.label=nil
                                        self.refreshData.timeTb={}
                                        self.refreshData.label={}
                                        local recordPoint = self.refreshData.tableView:getRecordPoint()
                                        self.refreshData.tableView:reloadData()
                                        self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                                    end
                                end
                            end
                            local matchId=serverWarPersonalVoApi:getServerWarId()
                            local detailId=serverWarPersonalVoApi:getConnectId(matchId,roundID,groupID,battleID)
                            socketHelper:crossGetbetreward(matchId,detailId,callback1)
                        end
                    end
                    local rewardItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rewardHandler,2,getlocal("activity_continueRecharge_reward"),25)
                    rewardItem:setScale(0.8)
                    local rewardMenu=CCMenu:createWithItem(rewardItem)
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
        self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-180),nil)
        self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.refreshData.tableView:setPosition(ccp(20,100))
        self.bgLayer:addChild(self.refreshData.tableView,2)
        self.refreshData.tableView:setMaxDisToBottomOrTop(120)

        self:addForbidSp(self.bgLayer,size,layerNum)
    end

    if serverWarPersonalVoApi:checkStatus()<30 then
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
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 22
        end
        local sendFlowerItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sendFlowerHandler,2,getlocal("serverwar_go_send_flower"),fontSize)
        local sendFlowerMenu=CCMenu:createWithItem(sendFlowerItem);
        sendFlowerMenu:setPosition(ccp(dialogBg:getContentSize().width/2,60))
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

function smallDialog:initUrgentTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,leftBtnStr,rightBtnStr,leftCallBack,rightCallBack,isShowClose,item)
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
    
    if isShowClose==true then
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
    end
    
    if title then
        local titleLb=GetTTFLabel(title,40)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    if item then
        local pic=item.pic
        local icon = CCSprite:createWithSpriteFrameName(pic)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(75,self.bgSize.height/2+20))
        self.bgLayer:addChild(icon,1)

        -- local str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        -- local nameLable = GetTTFLabelWrap(str,25,CCSize(self.bgSize.width-180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        local nameLable = GetTTFLabelWrap(getlocal(item.name),25,CCSize(self.bgSize.width-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameLable:setAnchorPoint(ccp(0.5,0.5))
        nameLable:setPosition(ccp((self.bgSize.width-150)/2+130,self.bgSize.height-120))
        self.bgLayer:addChild(nameLable,1)
        nameLable:setColor(G_ColorGreen)

        -- str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
        -- local descLable = GetTTFLabelWrap(str,25,CCSize(self.bgSize.width-180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        local descLable = GetTTFLabelWrap(getlocal(item.desc),25,CCSize(self.bgSize.width-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLable:setAnchorPoint(ccp(0.5,0.5))
        descLable:setPosition(ccp((self.bgSize.width-150)/2+133,180))
        self.bgLayer:addChild(descLable,1)
    end

    --取消
    local function rightHandler()
         PlayEffect(audioCfg.mouseClick)
         if rightCallBack~=nil then
            rightCallBack()
         end
         self:close()
    end
    local cancleItem
    if rightBtnStr and rightBtnStr~="" then
        cancleItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,rightBtnStr,25)
    else
        cancleItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rightHandler,2,getlocal("cancel"),G_t10)
    end
    -- local cancleItem=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",rightHandler,2,rightStr,25)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    --确定
    local function leftHandler()
        PlayEffect(audioCfg.mouseClick)
        if leftCallBack then
            leftCallBack()
        end
        self:close()
    end
    local leftStr=getlocal("ok")
    if leftBtnStr and leftBtnStr~="" then
        leftStr=leftBtnStr
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",leftHandler,2,leftStr,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(sureMenu)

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



--关卡科技信息面板
function smallDialog:showTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,cid)
      local sd=smallDialog:new()
      local dialog=sd:initTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,cid)
      return sd
end
function smallDialog:initTechInfoDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,cid)
    self.isTouch=true
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local challengeTechCfg=checkPointVoApi:getChallengeTechCfg()
    local id=(tonumber(cid) or tonumber(RemoveFirstChar(cid)))
    local cfg=challengeTechCfg[cid]
    
    local pic=cfg.icon
    local valueTab=cfg.value
    local isEffect,level=checkPointVoApi:getTechIsEffect(id)
    local isRewardTb=checkPointVoApi:getTechEffectTab(id)

    local lbSize=18
    local lbHeight=0
    local tempLbHeight=0
    local wSpace=20+30
    local hSpace=5
    local heiSpace=160

    if G_is5x(1, 0)==0 then
        lbSize=16
        hSpace=0
    end

    for k,v in pairs(valueTab) do
        local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
        if cRewardCfg and cRewardCfg.sid then
            local nameStr=getlocal(cfg.name,{k})
            -- nameStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local nameLb=GetTTFLabelWrap(nameStr,22,CCSize(size.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

            local effectStr=""
            local color
            local isReward=1
            if isReward==1 then
                if k>1 then
                    for i=1,k do
                        local isReward1=0
                        if isReward1==0 then
                            effectStr=getlocal("not_effect")
                            color=G_ColorRed
                        end
                    end
                end
                if level==k then
                    effectStr=getlocal("into_effect")
                    color=G_ColorYellowPro
                end
            end
            -- effectStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local effectLb=GetTTFLabelWrap(effectStr,22,CCSize(180,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)

            local tmpHeight
            if nameLb:getContentSize().height>effectLb:getContentSize().height then
                tmpHeight=nameLb:getContentSize().height
            else
                tmpHeight=effectLb:getContentSize().height
            end

            local percent=(tonumber(cfg.value[k])*100).."%%"
            local descStr=getlocal(cfg.description,{percent})
            -- str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            -- descStr=str
            -- local desc1=GetTTFLabelWrap(str,lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local desc1=GetTTFLabelWrap(getlocal("effect"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local desc2=GetTTFLabelWrap(descStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

            
            local getConditionsStr=""
            local desc3=GetTTFLabelWrap(getlocal("get_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
            if cRewardCfg and cRewardCfg.sid then
                getConditionsStr=getlocal("challenge_tech_get_conditions",{cRewardCfg.sid,star})
            end
            local desc4=GetTTFLabelWrap(getConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

            local openConditionsStr=""
            local desc5
            local desc6
            if k>1 then
                desc5=GetTTFLabelWrap(getlocal("open_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                -- local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
                -- if cRewardCfg and cRewardCfg.sid then
                    openConditionsStr=getlocal("challenge_tech_open_conditions",{getlocal("sample_challenge_tech_name_"..id),k-1})
                -- end
                desc6=GetTTFLabelWrap(openConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end

            if desc5 and desc6 then
                tempLbHeight=tempLbHeight+tmpHeight+desc1:getContentSize().height+desc2:getContentSize().height+desc3:getContentSize().height+desc4:getContentSize().height+desc5:getContentSize().height+desc6:getContentSize().height+hSpace*7+10
            else
                tempLbHeight=tempLbHeight+tmpHeight+desc1:getContentSize().height+desc2:getContentSize().height+desc3:getContentSize().height+desc4:getContentSize().height+hSpace*5+10
            end
        end
    end

    size.height=tempLbHeight+heiSpace+50
    self.bgSize=size
    self.bgLayer:setContentSize(size)



    local spSize=100
    local iconSp = CCSprite:createWithSpriteFrameName(pic)
    local scale=spSize/iconSp:getContentSize().width
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(ccp(spSize/2+20,size.height-spSize/2-40))
    self.bgLayer:addChild(iconSp,1)
    iconSp:setScale(scale)

    local titleStr=getlocal("sample_challenge_tech_name_"..id)
    -- titleStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local titleLb=GetTTFLabelWrap(titleStr,25,CCSize(size.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(ccp(120,size.height-40))
    self.bgLayer:addChild(titleLb,1)
    titleLb:setColor(G_ColorGreen)

    local levelStr
    local color
    if isEffect==true then
        levelStr=getlocal("current_level",{level})
        color=G_ColorWhite
    else
        levelStr=getlocal("not_open")
        color=G_ColorRed
    end
    -- levelStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local levelLb=GetTTFLabelWrap(levelStr,22,CCSize(size.width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    levelLb:setAnchorPoint(ccp(0,0.5))
    levelLb:setPosition(ccp(120,size.height-120))
    self.bgLayer:addChild(levelLb,1)
    levelLb:setColor(color)

    local lineSP=CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSP:setAnchorPoint(ccp(0.5,0.5))
    lineSP:setScaleX(size.width/lineSP:getContentSize().width)
    lineSP:setPosition(ccp(size.width/2,size.height-150))
    self.bgLayer:addChild(lineSP,1)


    for k,v in pairs(valueTab) do
        local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
        if cRewardCfg and cRewardCfg.sid then
            local lbPosY=size.height-heiSpace-lbHeight

            local nameStr=getlocal(cfg.name,{k})
            -- nameStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local nameLb=GetTTFLabelWrap(nameStr,22,CCSize(size.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(ccp(wSpace-30,lbPosY))
            self.bgLayer:addChild(nameLb,1)

            local effectStr=""
            local color
            local isReward=0
            if isRewardTb and isRewardTb[k] then
                isReward=isRewardTb[k]
            end
            if isReward==1 then
                if k>1 then
                    for i=1,k do
                        local isReward1=0
                        if isRewardTb and isRewardTb[i] then
                            isReward1=isRewardTb[i]
                        end
                        if isReward1==0 then
                            effectStr=getlocal("not_effect")
                            color=G_ColorRed
                        end
                    end
                end
                if level==k then
                    effectStr=getlocal("into_effect")
                    color=G_ColorYellowPro
                end
            end
            -- effectStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            local effectLb=GetTTFLabelWrap(effectStr,22,CCSize(180,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
            effectLb:setAnchorPoint(ccp(1,1))
            effectLb:setPosition(ccp(size.width-30,lbPosY))
            self.bgLayer:addChild(effectLb,1)
            if color then
                effectLb:setColor(color)
            end

            local tmpHeight
            if nameLb:getContentSize().height>=effectLb:getContentSize().height then
                tmpHeight=nameLb:getContentSize().height
            else
                tmpHeight=effectLb:getContentSize().height
            end

            local percent=(tonumber(cfg.value[k])*100).."%%"
            local descStr=getlocal(cfg.description,{percent})
            -- str="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
            -- descStr=str
            -- local desc1=GetTTFLabelWrap(str,lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local desc1=GetTTFLabelWrap(getlocal("effect"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            desc1:setAnchorPoint(ccp(0,1))
            desc1:setPosition(ccp(wSpace,lbPosY-tmpHeight-hSpace))
            self.bgLayer:addChild(desc1,1)
            local desc2=GetTTFLabelWrap(descStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            desc2:setAnchorPoint(ccp(0,1))
            desc2:setPosition(ccp(wSpace+30-30,lbPosY-tmpHeight-desc1:getContentSize().height-hSpace*2))
            self.bgLayer:addChild(desc2,1)
            desc2:setColor(G_textColor2)

            
            local getConditionsStr=""
            local desc3=GetTTFLabelWrap(getlocal("get_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            desc3:setAnchorPoint(ccp(0,1))
            desc3:setPosition(ccp(wSpace,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-hSpace*3))
            self.bgLayer:addChild(desc3,1)
            local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
            if cRewardCfg and cRewardCfg.sid then
                getConditionsStr=getlocal("challenge_tech_get_conditions",{cRewardCfg.sid,star})
            end
            local desc4=GetTTFLabelWrap(getConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            desc4:setAnchorPoint(ccp(0,1))
            desc4:setPosition(ccp(wSpace+30-30,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-desc3:getContentSize().height-hSpace*4))
            self.bgLayer:addChild(desc4,1)

            local checkPointVo=checkPointVoApi:getCheckPointVoBySid(cRewardCfg.sid)
            if checkPointVo.starNum and checkPointVo.starNum>=star then
                desc4:setColor(G_textColor2)
            else
                desc4:setColor(G_ColorRed)
            end

            local openConditionsStr=""
            local desc5
            local desc6
            if k>1 then
                desc5=GetTTFLabelWrap(getlocal("open_conditions"),lbSize,CCSize(size.width-wSpace-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc5:setAnchorPoint(ccp(0,1))
                desc5:setPosition(ccp(wSpace,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-desc3:getContentSize().height-desc4:getContentSize().height-hSpace*5))
                self.bgLayer:addChild(desc5,1)
                -- local cRewardCfg,star=checkPointVoApi:getCRewardCfgByTech(id,k)
                -- if cRewardCfg and cRewardCfg.sid then
                    openConditionsStr=getlocal("challenge_tech_open_conditions",{getlocal("sample_challenge_tech_name_"..id),k-1})
                -- end
                desc6=GetTTFLabelWrap(openConditionsStr,lbSize,CCSize(size.width-wSpace-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                desc6:setAnchorPoint(ccp(0,1))
                desc6:setPosition(ccp(wSpace+30-30,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-desc3:getContentSize().height-desc4:getContentSize().height-desc5:getContentSize().height-hSpace*6))
                self.bgLayer:addChild(desc6,1)
                desc6:setColor(G_textColor2)
                for i=1,(k-1) do
                    local isReward2=0
                    if isRewardTb and isRewardTb[i] then
                        isReward2=isRewardTb[i]
                    end
                    if isReward2==0 then
                        desc6:setColor(G_ColorRed)
                    end
                end
            end

            local lineSP=CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSP:setAnchorPoint(ccp(0.5,0.5))
            lineSP:setScaleX(size.width/lineSP:getContentSize().width)
            if desc5 and desc6 then
                lineSP:setPosition(ccp(size.width/2,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-desc3:getContentSize().height-desc4:getContentSize().height-desc5:getContentSize().height-desc6:getContentSize().height-hSpace*7-5))
            else
                lineSP:setPosition(ccp(size.width/2,lbPosY-tmpHeight-desc1:getContentSize().height-desc2:getContentSize().height-desc3:getContentSize().height-desc4:getContentSize().height-hSpace*5-5))
            end
            self.bgLayer:addChild(lineSP,1)

            if desc5 and desc6 then
                lbHeight=lbHeight+tmpHeight+desc1:getContentSize().height+desc2:getContentSize().height+desc3:getContentSize().height+desc4:getContentSize().height+desc5:getContentSize().height+desc6:getContentSize().height+hSpace*7+10
            else
                lbHeight=lbHeight+tmpHeight+desc1:getContentSize().height+desc2:getContentSize().height+desc3:getContentSize().height+desc4:getContentSize().height+hSpace*5+10
            end
        end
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
    --touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:initJoinAllianceDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,isShowReward,chatDialog)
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
    
    if title then
        local titleLb=GetTTFLabel(title,40)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    local capInSet = CCRect(20, 20, 10, 10)
    local function touch(hd,fn,idx)
    end
    local headBg=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",capInSet,touch)
    headBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,120))
    headBg:ignoreAnchorPointForPosition(false)
    headBg:setAnchorPoint(ccp(0.5,1))
    headBg:setIsSallow(false)
    headBg:setTouchPriority(-(layerNum-1)*20-1)
    headBg:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-90))
    self.bgLayer:addChild(headBg,1)

    local inRect=CCRect(168, 86, 10, 10)
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgSize.height-110-headBg:getContentSize().height-80))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(layerNum-1)*20-1)
    backSprie:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-90-headBg:getContentSize().height))
    self.bgLayer:addChild(backSprie,1)


    if isShowReward==true then
        local rewardTab=FormatItem(playerCfg.firstJoinAllianceCfg.reward) or {}
        local reward=rewardTab[1]
        if reward then 
            local scale
            local rewardSp,scale=G_getItemIcon(reward,100,true,layerNum)
            rewardSp:setAnchorPoint(ccp(0.5,0.5))
            rewardSp:setPosition(ccp(70,headBg:getContentSize().height/2))
            headBg:addChild(rewardSp,1)
            G_addRectFlicker(rewardSp,1.4,1.4)
            rewardSp:setScale(0.9)
        end

        local descTv=G_LabelTableView(CCSize(280,headBg:getContentSize().height-10),getlocal("join_alliance_reward"),22,kCCTextAlignmentLeft)
        descTv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        descTv:setPosition(ccp(130,5))
        headBg:addChild(descTv,2)
        descTv:setMaxDisToBottomOrTop(50)

        local function rewardHandler(tag,object)          
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    base.joinReward=1
                    if self.menuItemAward then
                        self.menuItemAward:setEnabled(false)
                    end
                    if sData.data and sData.data.reward then
                        local reward=FormatItem(sData.data.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    self:close()
                end
            end
            socketHelper:allianceOncereward(rewardCallback)
        end
        self.menuItemAward=GetButtonItem("TaskBtnGet.png","TaskBtnGet_Down.png","TaskBtnGet_Down.png",rewardHandler,nil,nil,0)
        local menuAward=CCMenu:createWithItem(self.menuItemAward)
        menuAward:setPosition(ccp(self.bgSize.width-100,headBg:getContentSize().height/2))
        menuAward:setTouchPriority(-(layerNum-1)*20-4)
        headBg:addChild(menuAward,1)
        if allianceVoApi:isHasAlliance() and base.joinReward==0 then
            self.menuItemAward:setEnabled(true)
        else
            self.menuItemAward:setEnabled(false)
        end
    else
        local allianceSp = CCSprite:createWithSpriteFrameName("gong_hui_building.png")
        allianceSp:setAnchorPoint(ccp(0.5,0.5))
        allianceSp:setPosition(ccp(75,headBg:getContentSize().height/2-5))
        headBg:addChild(allianceSp,1)
        allianceSp:setScale(0.4)

        local descTv=G_LabelTableView(CCSize(380,headBg:getContentSize().height-10),getlocal("join_alliance_desc"),22,kCCTextAlignmentLeft,G_ColorYellowPro)
        descTv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        descTv:setPosition(ccp(150,5))
        headBg:addChild(descTv,2)
        descTv:setMaxDisToBottomOrTop(50)
    end

    if allianceVoApi:isHasAlliance() then
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgSize.height-110-headBg:getContentSize().height))
    else
        local function gotoAllianceHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:close()
            if chatDialog then
                chatDialog:close()
            end
            if allianceVoApi:isHasAlliance()==false then
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
                local td=allianceDialog:new(1,3)
                G_AllianceDialogTb[1]=td
                local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
                sceneGame:addChild(dialog,3)
                if tag==1 then
                    td:tabClick(1)
                end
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
            end
        end
        local createItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoAllianceHandler,1,getlocal("create_alliance"),25,101)
        local createdMenu=CCMenu:createWithItem(createItem)
        createdMenu:setPosition(ccp(size.width/2-120,50))
        createdMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(createdMenu)

        local joinItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoAllianceHandler,2,getlocal("join_alliance"),25,101)
        local joinMenu=CCMenu:createWithItem(joinItem)
        joinMenu:setPosition(ccp(size.width/2+120,50))
        joinMenu:setTouchPriority(-(layerNum-1)*20-4)
        dialogBg:addChild(joinMenu)
    end

    
    local msgTab={
        {title="join_alliance_title_1",desc="join_alliance_desc_1",height=0},
        {title="join_alliance_title_2",desc="join_alliance_desc_2",height=0},
        {title="join_alliance_title_3",desc="join_alliance_desc_3",height=0},
        {title="join_alliance_title_4",desc="join_alliance_desc_4",height=0},
        {title="join_alliance_title_5",desc="join_alliance_desc_5",height=0},
    }
    local isMoved=false
    local cellWidth=backSprie:getContentSize().width-10
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(msgTab)
        elseif fn=="tableCellSizeForIndex" then
            local msg=msgTab[idx+1]
            local title=getlocal(msg.title) or ""
            local desc=getlocal(msg.desc) or ""
            if msg.height==0 then
                local starSize=36
                local titleLb=GetTTFLabelWrap(title,25,CCSize(cellWidth-starSize-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local descLb=GetTTFLabelWrap(desc,22,CCSize(cellWidth-starSize-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                msg.height=titleLb:getContentSize().height+descLb:getContentSize().height+50
            end
            local tmpSize=CCSizeMake(cellWidth,msg.height)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local msg=msgTab[idx+1] or {}
            local title=getlocal(msg.title) or ""
            local desc=getlocal(msg.desc) or ""
            local cellHeight=msg.height or 0

            local starSize=36
            local titleLb=GetTTFLabelWrap(title,25,CCSize(cellWidth-starSize-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local descLb=GetTTFLabelWrap(desc,22,CCSize(cellWidth-starSize-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            if msg.height==0 then
                msg.height=titleLb:getContentSize().height+descLb:getContentSize().height+50
                cellHeight=msg.height
            end

            local starSprie = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSprie:setAnchorPoint(ccp(0.5,0.5))
            starSprie:setPosition(ccp(starSize/2+5,cellHeight-starSize/2-5))
            -- starSprie:setScale(starSize/starSprie:getContentSize().width)
            cell:addChild(starSprie,1)

            titleLb:setAnchorPoint(ccp(0,1))
            titleLb:setPosition(ccp(starSize+15,cellHeight-10))
            cell:addChild(titleLb,1)
            titleLb:setColor(G_ColorGreen)

            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(starSize+15,cellHeight-titleLb:getContentSize().height-20))
            cell:addChild(descLb,1)

            local lineSP=CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSP:setAnchorPoint(ccp(0.5,0.5))
            lineSP:setScaleX(cellWidth/lineSP:getContentSize().width)
            -- lineSP:setScaleY(1.2)
            lineSP:setPosition(ccp(cellWidth/2,5))
            cell:addChild(lineSP,2)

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
    local descTableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,backSprie:getContentSize().height-10),nil)
    descTableView:setTableViewTouchPriority(-(layerNum-1)*20-2)
    descTableView:setPosition(ccp(5,5))
    backSprie:addChild(descTableView,2)
    descTableView:setMaxDisToBottomOrTop(120)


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


function smallDialog:initBindingSureDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler,title)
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
    
    if title then
        local titleLb=GetTTFLabel(title,40)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
        dialogBg:addChild(titleLb)
    end

    local function bindingAccountHandler(tag,object)
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler(tag,object)
         end
         self:close()
    end
    --facebook账号绑定按钮
    local facebookItem=GetButtonItem("BtnFacebook.png","BtnFacebookDown.png","BtnFacebookDown.png",bindingAccountHandler,1,getlocal("facebook_account"),25,101)
    local facebookMenu=CCMenu:createWithItem(facebookItem);
    facebookMenu:setPosition(ccp(size.width/2,190))
    facebookMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(facebookMenu)

    local textLable = tolua.cast(facebookItem:getChildByTag(101),"CCLabelTTF")
    textLable:setPosition(textLable:getPositionX()+20,textLable:getPositionY())

    --自定义账号绑定按钮
    local customItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn_Down.png",bindingAccountHandler,2,getlocal("custom_account"),25,101)
    local customMenu=CCMenu:createWithItem(customItem);
    customMenu:setPosition(ccp(size.width/2,90))
    customMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(customMenu)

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

function smallDialog:showRewardItemDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack)
      local sd=smallDialog:new()
      sd:initRewardItemDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack)
      return sd
end
function smallDialog:initRewardItemDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack)
    if G_isPressedPkg()==false then
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function closeHandler(tag,object)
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
    
    local btnSize=30
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        btnSize=22
    end
    local closeBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",closeHandler,nil,getlocal("confirm"),btnSize)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width/2-closeBtnItem:getContentSize().width/2,20))
    self.bgLayer:addChild(self.closeBtn,2)
    
    
    local bgHeight=0
    if (award and SizeOfTable(award)>0) then
        height=120
        bgHeight=bgHeight+height    
        if award then
            local awardNum=SizeOfTable(award)
            
            local awardHeight=(math.ceil(awardNum/2)+1)*120+20
            for k,v in pairs(award) do
                if v and v.name and v.num then
                    local awidth = 30+((k-1)%2)*280
                    local aheight = awardHeight-(math.floor((k+1)/2))*120+80-75
                    local iconSize=100
                    local icon,scale=G_getItemIcon(v,iconSize,true,layerNum,nil,nil,nil,nil,nil,true)
                    if icon then
                        icon:setAnchorPoint(ccp(0,0))
                        icon:setPosition(ccp(awidth,aheight+bgHeight-height))
                        icon:setTouchPriority(-(layerNum-1)*20-3)
                        self.bgLayer:addChild(icon,1)
                        icon:setScale(scale)
                    end

                    local nameSize=25
                    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                        nameSize=16
                    end
                    local nameLable = GetTTFLabelWrap(v.name,nameSize,CCSize(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLable:setAnchorPoint(ccp(0,1))
                    nameLable:setPosition(ccp(awidth+iconSize+5,aheight+100+bgHeight-height))
                    self.bgLayer:addChild(nameLable,1)

                    -- local numLable = GetTTFLabel(v.num,25)
                    -- numLable:setAnchorPoint(ccp(0,0))
                    -- numLable:setPosition(ccp(awidth+iconSize+5,aheight+5+bgHeight-height))
                    -- self.bgLayer:addChild(numLable,1)
                end
            end
            bgHeight=bgHeight+awardHeight
        else
            bgHeight=bgHeight+120+40+20
        end
        
        -- bgHeight=bgHeight+60

    end

    local fontSize = 35
    if G_getCurChoseLanguage()~="cn" then
        fontSize = 30
    end

    -- 礼包名称
    local titleStr = getlocal("Exchange_reward")
    if title and title~="" then
        titleStr = title
    end
    local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(titleLb,1)
    
    fontSize = 25
    if G_getCurChoseLanguage()~="cn" then
        fontSize = 22
    end
    -- 礼包描述
    local descStr = getlocal("code_reward_desc")
    if desc and desc~="" then
        descStr = desc
    end
    local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(size.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(descLb,1)
    
    bgHeight = bgHeight + descLb:getContentSize().height

    local bgSize=CCSizeMake(size.width,bgHeight)
    self.bgLayer:setContentSize(bgSize)

    titleLb:setPosition(ccp(size.width/2,bgHeight-45))
    descLb:setPosition(ccp(30,bgHeight-100))

    if self.isUseAmi then
        self:show()
    end
    
    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,1);
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function smallDialog:initSearchEquipDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,isRefitTank,msgContent,isAddDesc,addDesc,isRebates,isJunshijiangtan,isShowReward,isSureFun,bottomStr)
    print(isAddDesc,addDesc,isShowReward)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    self.isSizeAmi=isSizeAmi
    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    if self.isSizeAmi==true then
        dialogBg:setOpacity(150)
    end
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
    
    local titleLb=GetTTFLabelWrap(title,G_t4,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-55))
    dialogBg:addChild(titleLb)
    
    local lbSize=G_t5
    local cellWidth=490
    local cellHeight=120
    local isMoved=false

    print(isOneByOne,type(content),SizeOfTable(content))
    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
        self.message={}
    else
        self.message=content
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

            local item=self.message[idx+1] or {}
            local award=item.award
            local point=item.point
            local equipColor = item.color
            if award and award.name then
                local width=0
                local iconSize=100
                local icon
                if award.type and award.type=="h" then
                    icon = G_getItemIcon(award,iconSize,false,layerNum)
                elseif award.type and award.type=="e" then
                    if award.eType then
                        if award.eType=="a" then
                            icon = accessoryVoApi:getAccessoryIcon(award.key,80,iconSize)
                        elseif award.eType=="f" then
                            icon = accessoryVoApi:getFragmentIcon(award.key,80,iconSize)
                        elseif award.pic and award.pic~="" then
                            icon = CCSprite:createWithSpriteFrameName(award.pic)
                        end
                    end
                elseif award.equipId then
                    local eType=string.sub(award.equipId,1,1)
                    if eType=="a" then
                        icon = accessoryVoApi:getAccessoryIcon(award.equipId,80,iconSize)
                    elseif eType=="f" then
                        icon = accessoryVoApi:getFragmentIcon(award.equipId,80,iconSize)
                    elseif eType=="p" then
                        icon = CCSprite:createWithSpriteFrameName(accessoryCfg.propCfg[award.equipId].icon)
                    end
                elseif award.pic and award.pic~="" then
                    if award.key and award.key == "p677" then
                        icon = GetBgIcon(award.pic,nil,nil,80,100)
                    elseif award.key and award.key == "p3330" then
                        icon = GetBgIcon(award.pic,nil,nil,80,100)
                    elseif award.key and (award.key == "p4014" or award.key == "p3331" or award.key == "p4003" or award.key == "p4004" or award.key == "p4005" or award.key == "p4006" or award.key == "p4015" or award.key == "p4016" or award.key == "p4017" or award.key == "p4018" or award.key == "p4019" or award.key == "p4020")then
                        icon = GetBgIcon(award.pic,nil,nil,80,100)
                    elseif award.type=="se2" or award.key == "p4101" then
                         icon = GetBgIcon(award.pic,nil,award.iconbg,80,100)
                    elseif award.type and award.type=="p" then
                        icon = G_getItemIcon(award,iconSize,false,layerNum)
                    else
                        icon = CCSprite:createWithSpriteFrameName(award.pic)
                    end
                end
                
                local descStr=""
                if icon then
                    icon:setAnchorPoint(ccp(0.5,0.5))
                    local scale=iconSize/icon:getContentSize().width
                    icon:setScale(scale)
                    icon:setPosition(ccp(width+iconSize/2+30,cellHeight/2))
                    
                    if isRefitTank==true and point==1 then
                        G_addRectFlicker(icon,1.4*(icon:getContentSize().width/iconSize),1.4*(icon:getContentSize().width/iconSize))
                    end
                    cell:addChild(icon,1)
                    local rewardLb
                    if msgContent and SizeOfTable(msgContent)>0 then
                        -- icon:setPosition(ccp(width+iconSize/2+30,cellHeight/2))

                        local showData=msgContent[idx+1]
                        local showStr
                        local color=G_textColor
                        if type(showData)=="table" then
                            showStr=showData[1]
                            color=showData[2]
                            if showData[3] then
                              icon:setScale(showData[3])
                            end
                        else
                            showStr=showData
                        end
                        
                        -- if award.type=="h" and award.eType=="h" then
                        --     showStr=getlocal("congratulationsGet",{award.name})
                        -- else
                        --     showStr=getlocal("congratulationsGet",{award.name.." x"..award.num})
                        -- end
                        rewardLb=GetTTFLabelWrap(showStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        if color then
                            rewardLb:setColor(color)
                        end
                    elseif isTip==true then
                        rewardLb=GetTTFLabelWrap(getlocal("activity_equipSearch_desc_tip",{award.name,award.num,point}),lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    elseif isShowReward == true then
                        rewardLb=GetTTFLabelWrap(getlocal("vip_tequanlibao_geshihua",{award.name,award.num}),lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    elseif award.type=="p" and award.equipId then
                        local eType=string.sub(award.equipId,1,1)
                        if (eType=="a" or eType=="f") and award.equipId~="f0" then
                            if isRoulette==true then
                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                            elseif isRefitTank==true then
                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                            elseif isAddDesc==true then
                                descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,"*"..award.num,addDesc,"*"..point})
                            else
                                descStr=getlocal("activity_equipSearch_reward_inbag",{award.name,award.num,point})
                            end
                            rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        else
                            if isRoulette==true then
                                descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                            elseif isRefitTank==true then
                                descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
                            elseif isAddDesc==true then
                                descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,award.num,addDesc,"*"..point})
                            else
                                descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
                            end
                            rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        end
                    else
                        if isRoulette==true then
                            descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                        elseif isRefitTank==true then
                            descStr=getlocal("active_lottery_reward_tank",{award.name,"*"..award.num})
                        elseif isAddDesc==true then
                            descStr=getlocal("active_kuangnuzhishi_getreward",{award.name,"*"..award.num,addDesc,"*"..point})
                        elseif isRebates == true then
                            descStr=getlocal("activity_shengdankuanghuan_RebatesAllRewardTip",{award.name,point,award.num})
                        elseif isJunshijiangtan == true then
                            descStr=getlocal("active_junshijiangtan_getreward",{award.name,award.num,award.point})
			                  else
                            descStr=getlocal("activity_equipSearch_reward",{award.name,award.num,point})
                        end
                        rewardLb=GetTTFLabelWrap(descStr,lbSize,CCSizeMake(cellWidth-120-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    end
                    rewardLb:setAnchorPoint(ccp(0,0.5))
                    rewardLb:setPosition(ccp(width+iconSize+10+30,cellHeight/2))
                    cell:addChild(rewardLb,1)

                    if equipColor~=nil then
                        rewardLb:setColor(equipColor)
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
    
    local bottomDis=0
    if bottomStr and bottomStr~="" then
      bottomDis=30

      local bottomLb = GetTTFLabel(bottomStr, 22)
      bottomLb:setColor(G_ColorEquipBlue)
      bottomLb:setAnchorPoint(ccp(0.5,0.5))
      bottomLb:setPosition(ccp(size.width*0.5,size.height-90))
      self.bgLayer:addChild(bottomLb)
    end
    local isEnd=true
    if isTip==true or isShowReward == true then
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,520),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,45))
        self.bgLayer:addChild(self.tv,2)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,460-bottomDis),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,105))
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
        self.sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),G_t8,11)
        local sureMenu=CCMenu:createWithItem(self.sureBtn);
        sureMenu:setPosition(ccp(size.width/2,60))
        sureMenu:setTouchPriority(-(layerNum-1)*20-3);
        dialogBg:addChild(sureMenu)
        if SizeOfTable(content)>1 then
            isEnd=false
            tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("gemCompleted"))
        end
        if content and content.isEnd then
          isEnd=true
          tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
        end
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
    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
        local acArr=CCArray:create()
        for k,v in pairs(content) do
            local function showNextMsg()
                if self and self.tv and v then
                    local award=v.award
                    local point=v.point
                    if award and award.name then
                        table.insert(self.message,v)
                    end

                    self.tv:insertCellAtIndex(k-1)

                    if k==SizeOfTable(content) then
                        tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                        isEnd=true
                    end

                    local index=v.index
                    local pBen
                    if award.pBen then
                        pBen = award.pBen
                    end

                    if callBackHandler~=nil and isRefitTank==nil and isAddDesc==nil and isSureFun==nil then
                        if type(callBackHandler) == "table" then
                          callBackHandler[1](index,pBen)
                        else
                          callBackHandler(index,pBen)
                        end
                        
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

--bgSrc:9宫格背景图片 size:对话框大小     tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 isRichLabel:是否使用变色label
function smallDialog:initWorldGroundDetail(bgSrc,size,layerNum,textTab,textSize,textColorTab,title,pic)
    
    self.isTouch=true
    self.isUseAmi=true
    local function tmpFunc()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    
-- 计算lable     
    local sizeLb=0;
    
    for k,v in pairs(textTab) do
        local textWidth = 450
        local lable=nil
        local purStr = nil
        local sizeLable = nil

        lable = GetTTFLabelWrap(v,textSize,CCSize(textWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        sizeLable = lable
        
        
        if textColorTab~=nil then
            if textColorTab[k]~= nil then
                lable:setColor(textColorTab[k])
            else
                lable:setColor(G_ColorWhite)   
            
            end
        end

        lable:setAnchorPoint(ccp(0,0));
        lable:setPosition(ccp(210,sizeLb+30))
        
        self.bgLayer:addChild(lable,2);
        
        sizeLb = sizeLb+sizeLable:getContentSize().height;
        print(sizeLb)

    end 

    if pic ~= nil then
      local groundIcon = CCSprite:createWithSpriteFrameName(pic)
      groundIcon:setAnchorPoint(ccp(1,0.5))
      groundIcon:setPosition(ccp(180,(sizeLb+70)/2))
      self.bgLayer:addChild(groundIcon)
    end

    if title~=nil and title ~= "" then

        local titleLb = GetTTFLabel(title, 30)
        titleLb:setColor(G_ColorYellowPro)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(250, sizeLb+90))
        self.bgLayer:addChild(titleLb)

        local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
        lineSprite:setPosition(ccp(250,sizeLb+50))
        self.bgLayer:addChild(lineSprite,2)
        lineSprite:setScaleX(500/lineSprite:getContentSize().width)
        sizeLb=sizeLb+100
    end
    print(sizeLb)
    local bgLayerSize =CCSizeMake(500,sizeLb+50)
    if isUseSize~=nil and isUseSize == true then
        bgLayerSize =CCSizeMake(size.width,sizeLb+50)
    end
    self.bgLayer:setContentSize(bgLayerSize)
    self:show()


    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
      
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    return self.dialogLayer
    
end

--bgSrc:9宫格背景图片 size:对话框大小     tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 isRichLabel:是否使用变色label
--pType 图片类型（"p" 头像  "b" 头像框  "a"挂件  "e"聊天气泡）
function smallDialog:initPlayerPhotoDetail(layerNum,textTab,textSize,textColorTab,pic,isNew,pType)
    
    self.isTouch=true
    self.isUseAmi=true
    local function tmpFunc()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)--"TankInforPanel.png"  "PanelPopup.png"
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    
    
-- label     
    local sizeLb=180
    local txLabel = {}
    local labelH = 0
    local textWidth = 280
    for k,v in pairs(textTab) do
        
        local label=nil

        label = GetTTFLabelWrap(v,textSize,CCSize(textWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        
        
        if textColorTab~=nil then
            if textColorTab[k]~= nil then
                label:setColor(textColorTab[k])
            else
                label:setColor(G_ColorWhite)   
            
            end
        end

        label:setAnchorPoint(ccp(0,0))
        label:setPosition(ccp(210,sizeLb+30))
        
        self.bgLayer:addChild(label,2)
        
        sizeLb = sizeLb+label:getContentSize().height
        labelH = label:getContentSize().height
    end 

    local totalH = sizeLb + 60+labelH
    if pic ~= nil then
      if pType == "e" then
        local photoIcon=CCSprite:createWithSpriteFrameName(pic)
        photoIcon:setAnchorPoint(ccp(0.5,0.5))
        photoIcon:setPosition(ccp(120,(totalH)/2 + 35))
        self.bgLayer:addChild(photoIcon)
        photoIcon:setScale(150/math.max(photoIcon:getContentSize().width,photoIcon:getContentSize().height))
        local addWorld = GetTTFLabel(getlocal("playerPhoto_e_world"),20)
        addWorld:setAnchorPoint(ccp(0.5,0.5))
        addWorld:setPosition(ccp(photoIcon:getContentSize().width/2 + 10,photoIcon:getContentSize().height/2+2))
        photoIcon:addChild(addWorld)
      else
        local photoIcon=CCSprite:createWithSpriteFrameName("changePicBg.png")
        photoIcon:setAnchorPoint(ccp(0.5,0.5))
        photoIcon:setPosition(ccp(120,(totalH)/2 + 35))
        self.bgLayer:addChild(photoIcon)


        local iconSp=CCSprite:createWithSpriteFrameName(pic)
        iconSp:setScale(math.min(photoIcon:getContentSize().width/iconSp:getContentSize().width,photoIcon:getContentSize().height/iconSp:getContentSize().height))
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setPosition(getCenterPoint(photoIcon))
        photoIcon:addChild(iconSp,1)

        
        local iconBox=CCSprite:createWithSpriteFrameName("changePicBgBox.png")
        iconBox:setAnchorPoint(ccp(0.5,0.5))
        iconBox:setScale(photoIcon:getContentSize().width/iconBox:getContentSize().width)
        iconBox:setPosition(getCenterPoint(photoIcon))
        photoIcon:addChild(iconBox,2)
      end

      if isNew then
          local newIcon=CCSprite:createWithSpriteFrameName("changePic_new.png")
          newIcon:setAnchorPoint(ccp(0.5,0.5))
          newIcon:setRotation(20)
          newIcon:setScale(0.5)
          newIcon:setPosition(ccp(photoIcon:getContentSize().width-35,photoIcon:getContentSize().height-20))
          photoIcon:addChild(newIcon)
      end
    end

    

    -- totalH = totalH + 160
    self.bgSize=CCSizeMake(G_VisibleSizeWidth - 40,totalH)
    self.bgLayer:setContentSize(self.bgSize)

    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         self:close()
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.bgSize.width/2,80))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(sureMenu)

    self:show()


    local function touchDialog()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    self.dialogLayer:addChild(touchDialogBg,1)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    return self.dialogLayer
    
end

function smallDialog:initSearchDialog(bgSrc,size,fullRect,inRect,title,content,istouch,isuseami,layerNum,callBackHandler,isSizeAmi,isOneByOne,isTip,isRoulette,clickCallBack)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    self.isSizeAmi=isSizeAmi
    flickers = {}
    local function removeAllFlickers()
        for k,v in pairs(flickers) do
            if v[1] ~= nil and v[2] ~= nil then
                v[1]:removeFromParentAndCleanup(true)
            end
        end
        flickers = nil
    end

    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    if self.isSizeAmi==true then
        dialogBg:setOpacity(150)
    end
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
    
    local titleLb=GetTTFLabelWrap(title,25,CCSizeMake(size.width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-55))
    dialogBg:addChild(titleLb)
    
    local lbSize=22
    local cellWidth=490
    local cellHeight=120
    local isMoved=false

    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
        self.message={}
    else
        self.message=content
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
            local con = self.message[idx+1]
            local pic = con.icon
            local iconSize = 100
            local icon
            if pic then
              icon = CCSprite:createWithSpriteFrameName(pic)
            else
              icon = G_getItemIcon(con.item,iconSize)
            end
            icon:setAnchorPoint(ccp(0.5,0.5))
            local scale=iconSize/icon:getContentSize().width
            icon:setScale(scale)
            icon:setPosition(ccp(20+iconSize/2,cellHeight/2))
            cell:addChild(icon,1)
            local addFlicker = con.addFlicker
            if addFlicker == true then
                local sp = G_addRectFlicker(icon,1.4,1.4)
                table.insert(flickers, {sp=sp,icon=icon})
            end

            local tip=con.msg or ""
            local rewardLb=GetTTFLabelWrap(tip,lbSize,CCSizeMake(cellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rewardLb:setAnchorPoint(ccp(0,0.5))
            rewardLb:setPosition(ccp(40 + iconSize,cellHeight/2))
            cell:addChild(rewardLb,2)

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
    
    local isEnd=true
    if isTip==true then
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,520),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,45))
        self.bgLayer:addChild(self.tv,2)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,460),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
        self.tv:setPosition(ccp(60/2,105))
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
                    callBackHandler()
                end
                if clickBackHandler~=nil then
                    clickBackHandler()
                end
                removeAllFlickers()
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
                isEnd=true
            end
        end
        self.sureBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",confirmHandler,1,getlocal("ok"),25,11)
        local sureMenu=CCMenu:createWithItem(self.sureBtn);
        sureMenu:setPosition(ccp(size.width/2,60))
        sureMenu:setTouchPriority(-(layerNum-1)*20-3);
        dialogBg:addChild(sureMenu)
        if SizeOfTable(content)>1 then
            isEnd=false
            tolua.cast(self.sureBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("gemCompleted"))
        end
    end
    
    local function touchLuaSpr()
        if self.isTouch==true and isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                removeAllFlickers()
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
    if isOneByOne==true and type(content)=="table" and SizeOfTable(content)>1 then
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

                    local index=v.index
                    if callBackHandler~=nil then
                        callBackHandler(index)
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
--战力增长，数字从number1变到number2的特效
--posX和posY是动画出现的位置, 可以不传, 如果不传的话就默认出现在屏幕中间再偏上一点的位置
function smallDialog:showPowerChangeEffect(number1,number2,posX,posY,paramTb)
    if(number1==number2)then
        do return end
    end
    local sd=smallDialog:new()
    sd:initPowerChangeEffect(number1,number2,posX,posY,paramTb)
    return sd
end

-- bgSrc:9宫格背景图片 size:对话框大小 callBack:确定回调函数 title:标题 content:内容 isuseami:是否有动画效果 layerNum:层次
function smallDialog:initSureAndCancle(bgSrc,size,fullRect,inRect,callBack,title,content,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,isRichLabel,contentFontSize,propId,closeFun,worldCup,isLeftInMiddle,cacheStr)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    
    local descColor=nil
    local contentBkgPic="newUI_bkg9.png"
    if bgSrc=="acZqjlBkg.png" then
        size = CCSizeMake(540, G_getLS(360,390))
        inRect = CCRect(270, 140, 1, 1)
        contentBkgPic="acZqjlCellBkg.png"
        descColor=ccc3(0,0,0)
    else
        bgSrc = "newUI_bkg2.png"
    end
    if size == "platDeleteAccount" then
        size = CCSizeMake(540, G_getLS(450,570))
    elseif size == "rqxt" then
        size = CCSizeMake(540, G_getLS(450,570))
    else
        size = CCSizeMake(540, G_getLS(360,390))
    end
    inRect = CCRect(266, 60, 1, 1)

    if bgSrc=="acZqjlBkg.png" then
        size = CCSizeMake(540, G_getLS(360,390))
        inRect = CCRect(270, 140, 1, 1)
        contentBkgPic="acZqjlCellBkg.png"
        descColor=ccc3(0,0,0)
    else
        bgSrc = "newUI_bkg2.png"
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size

    if cacheStr then
        print("cacheStr....sureDialog....", cacheStr)
        local function getJumpFlag()
            local zoneId = base.curZoneID -- 服id
            local uid = playerVoApi:getUid() --玩家uid
            local cacheKey = zoneId.."@"..uid.."@"..cacheStr
            
            local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
            return str
        end

        -- flag  -- 0 不跳过 1 跳过
        local function setJumpFlag(flag)
            local flagValue = flag
            local zoneId = base.curZoneID -- 服id
            local uid = playerVoApi:getUid() --玩家uid
            local cacheKey = zoneId.."@"..uid.."@"..cacheStr
            CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
            CCUserDefault:sharedUserDefault():flush()
        end

        local temp = getJumpFlag()
        if temp == nil or temp == "" or tonumber(temp) == 0 then
        else
            if callBack~=nil then
              callBack()
            end
            self:close()
            return
        end

        local showSp1, showSp2
        local function jumpTouch()
            local temp = getJumpFlag()
            local setValue
            if temp == nil or temp == "" or tonumber(temp) == 0 then
                setValue = 1
                showSp1:setVisible(false)
                showSp2:setVisible(true)
            else
                setValue = 0
                showSp1:setVisible(true)
                showSp2:setVisible(false)
            end
            setJumpFlag(setValue)
        end
        local touchBg = G_addScale9Sp(self.bgLayer, ccp(size.width*0.5, 136), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=3, layerNum=layerNum, callFun=jumpTouch})
        showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-G_getLS(60, 90), G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
        showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
        G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("acFknd_notTips"), G_getLS(18, 16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=ccc3(227,139,105)})

        local temp = getJumpFlag()
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        else
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        end
    end


    self.bgLayer:setContentSize(size)
    self:show()

    local function touchDialog()
      
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    if isShowClose==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            if closeFun then
              closeFun()
            end
            return self:close()
        end
        local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
        closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
        closeBtnItem:setPosition(size.width - 30, size.height - 23)
            
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(0, 0)
        dialogBg:addChild(self.closeBtn)
    end
    
    
    local titleLb = GetTTFLabel(title,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-26))
    dialogBg:addChild(titleLb)
    -- titleLb:setColor(G_subTabTitleColorSelected)
    
    local function nilFunc()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName(contentBkgPic,CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(size.width-20,size.height-180))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(10,110))
    
    local realalign,realValign=kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter
    if align~=nil then
        realalign=align
    end
    if valign~=nil then
        realValign=valign
    end

    local fontSize = G_t5
    if contentFontSize~=nil then
        fontSize = contentFontSize
    end
    
    local contentPosY = 205

    if isRichLabel~=nil then
        local contentLb,lbHeight = G_getRichTextLabel(content,nil,fontSize,(blackBg:getContentSize().width-40),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
        contentLb:setAnchorPoint(ccp(0,1))
        contentLb:setPosition(25,blackBg:getContentSize().height/2+lbHeight/2)
        blackBg:addChild(contentLb)
    else
        local contentLb=GetTTFLabelWrap(content,fontSize,CCSize(blackBg:getContentSize().width-50,0),realalign,realValign)
        contentLb:setAnchorPoint(ccp(0.5,0.5))
        contentLb:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height/2)
        blackBg:addChild(contentLb)
        if descColor then
            contentLb:setColor(descColor)
        end
    end
    
    --取消
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if cancleCallBack~=nil then
            cancleCallBack()
         end
         self:close()
    end
    local cancleItem
    local cancleBg = "newUI_btn4.png"
    if rightBtnStr and rightBtnStr~="" then
        if rightBtnStr == getlocal("ac_xnlh_fzdz") then
            cancleBg = "newUI_btn6.png"
        end
        if  cancleCallBack~=nil then
            cancleItem=GetButtonItem(cancleBg,cancleBg,cancleBg,cancleHandler,2,rightBtnStr,22)
        else
            cancleItem=GetButtonItem(cancleBg,cancleBg,cancleBg,cancleHandler,2,rightBtnStr,22)
        end
    else
        cancleItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",cancleHandler,2,getlocal("cancel"),22)
    end
    -- local cancleItem=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",cancleHandler,2,rightStr,25)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if callBack~=nil then
          callBack()
        end
        self:close()
    end
    local leftStr=getlocal("ok")
    if leftBtnStr and leftBtnStr~="" then
        leftStr=leftBtnStr
    end
    local btnStr=getlocal("newUI_btn5.png")
    if leftStr==getlocal("daily_lotto_tip_2") then
        btnStr="newUI_btn6.png"
    end
    local sureItem=GetButtonItem(btnStr, btnStr, btnStr,sureHandler,2,leftStr,22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(sureMenu)

    if isLeftInMiddle == true then
        sureMenu:setPosition(ccp(dialogBg:getContentSize().width * 0.5, 60))
        cancleMenu:setVisible(false)
    end
    
    if propId then
        if propCfg["p"..propId] then
            local itemNum=bagVoApi:getItemNumId(propId) or 0
            local itemNumLb=GetTTFLabel(getlocal(propCfg["p"..propId].name)..": "..itemNum,22)
            itemNumLb:setPosition(ccp(120,90))
            dialogBg:addChild(itemNumLb,1)
            sureMenu:setPosition(ccp(120,50))
            cancleMenu:setPosition(ccp(size.width-120,50))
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
    self.dialogLayer:addChild(touchDialogBg,1);
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


-- bgSrc:9宫格背景图片 size:对话框大小 callBack:确定回调函数 title:标题 content:内容 isuseami:是否有动画效果 layerNum:层次
function smallDialog:initSureAndCancle2(bgSrc,size,fullRect,inRect,callBack,title,content,content2,isuseami,layerNum,align,valign,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose,content2Color)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 360)
    inRect = CCRect(266, 60, 1, 1)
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

    if isShowClose==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
        local closeBtnItem
        local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
        closeBtnItem:setPosition(0,0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
        dialogBg:addChild(self.closeBtn)
    end
    
    local titleLb=GetTTFLabel(title,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-22))
    dialogBg:addChild(titleLb)
    local realalign,realValign=kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter
    if align~=nil then
        realalign=align
    end
    if valign~=nil then
        realValign=valign
    end

    local function nilFunc()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(size.width-20,size.height-190))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(2,120))

    local contentLb=GetTTFLabelWrap(content,22,CCSize(size.width-60,0),realalign,realValign)
    contentLb:setAnchorPoint(ccp(0.5,0.5))
    contentLb:setPosition(ccp(size.width/2,size.height/2+30))
    dialogBg:addChild(contentLb)

    if content2 then
      if type(content2) == "table" then
        contentLb:setPosition(ccp(size.width/2,size.height/2+30*SizeOfTable(content2)))
        local posY = contentLb:getPositionY() - contentLb:getContentSize().height/2
        for i=1,SizeOfTable(content2) do
          if content2[i] then
            local content2Lb=GetTTFLabelWrap(content2[i],22,CCSize(size.width-60,0),realalign,realValign)
            content2Lb:setAnchorPoint(ccp(0.5,0.5))
            content2Lb:setPosition(ccp(size.width/2,posY-content2Lb:getContentSize().height/2+20))
            if i == 1 then
              content2Lb:setColor(G_ColorYellowPro)
            else
              content2Lb:setColor(G_weakWarningColor)
            end
            dialogBg:addChild(content2Lb)
            posY = posY-content2Lb:getContentSize().height-10
          end
        end
      else
        local content2Lb=GetTTFLabelWrap(content2,22,CCSize(size.width-60,0),realalign,realValign)
        content2Lb:setAnchorPoint(ccp(0.5,0.5))
        content2Lb:setPosition(ccp(size.width/2,size.height/2-contentLb:getContentSize().height/2-content2Lb:getContentSize().height/2+20))
        content2Lb:setColor(content2Color or G_ColorYellowPro)
        dialogBg:addChild(content2Lb)
      end
    end
    
    --取消
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if cancleCallBack~=nil then
            cancleCallBack()
         end
         self:close()
    end
    local cancleItem
    if rightBtnStr and rightBtnStr~="" then
        cancleItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",cancleHandler,2,rightBtnStr,22)
    else
        cancleItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",cancleHandler,2,getlocal("cancel"),22)
    end
    -- local cancleItem=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",cancleHandler,2,rightStr,25)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        callBack()
        self:close()
    end
    local leftStr=getlocal("ok")
    if leftBtnStr and leftBtnStr~="" then
        leftStr=leftBtnStr
    end
    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",sureHandler,2,leftStr,22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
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

function smallDialog:initTableViewSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,callBackHandler,isAutoHeight,contentSize)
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
    
    local titleLb=GetTTFLabel(title,40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)
    
    local tvWidth=size.width-60
    local tvHeight=570
    if isAutoHeight and isAutoHeight==true then
        tvHeight=size.height-230
    end
    local contentLb=GetTTFLabelWrap(content,28,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    local cellHeight=contentLb:getContentSize().height+300
    if cellHeight>2048 then
        cellHeight=2048
    end
    local cellWidth=tvWidth
    local isMoved=false
    
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cs= 28
            if contentSize then
              cs = contentSize
            end
            print(cs)
            print(contentSize)
            local contentLb1=GetTTFLabelWrap(content,cs,CCSizeMake(tvWidth,cellHeight),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            contentLb1:setAnchorPoint(ccp(0,1))
            contentLb1:setPosition(0,cellHeight)
            cell:addChild(contentLb1,1)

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

function smallDialog:initTableViewSureWithColorTb(bgSrc,size,fullRect,inRect,title,contentTb,colorTb,isuseami,layerNum,callBackHandler)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHander()
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-22.5))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)
    
    local tvWidth=size.width-60
    local tvHeight=size.height-65-90
    local lbTb={}
    local posY=0
    for k,v in pairs(contentTb) do
        local contentLb=GetTTFLabelWrap(v,G_t5,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        contentLb:setAnchorPoint(ccp(0,1))
        if(colorTb and colorTb[k])then
          contentLb:setColor(colorTb[k])
        end
        posY=posY+contentLb:getContentSize().height
        contentLb:setPosition(ccp(0,posY))
        table.insert(lbTb,contentLb)
    end
    local cellHeight=posY+25
    if cellHeight>2048 then
        cellHeight=2048
    end
    local cellWidth=tvWidth
    local isMoved=false
    
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            for k,v in pairs(lbTb) do
              cell:addChild(v,1)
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
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    tableView:setTableViewTouchPriority(-(layerNum-1)*20-2)
    tableView:setPosition(ccp(30,90))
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

    local sureItem=GetButtonItem6("newUI_btn5.png",cancleHandler,getlocal("ok"),G_getLS(20,16))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(size.width/2,55))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6)
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

--params 参数 关卡扫荡中包含(raidType 1 关卡扫荡 0补给线扫荡... 2 徽章副本扫荡)
function smallDialog:initECRaidDialog(title,content,isuseami,layerNum,lbColor,callBackHandler,isOneByOne,params)
    local size = CCSizeMake(600,800)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local raidType = 0
    local continueRaidNum = 0
    local repairType
    local isElite
    local heroEquipExploreId
    local medalData
    local eachLineNum = 5 -- 每行奖励图标展示的个数
    if params then
      if params.type then
        raidType = params.type
      end
      if params.num then
         continueRaidNum = params.num
      end
      if params.repairType then
         repairType = params.repairType
      end

      if params.isElite then
         isElite = params.isElite
      end

      if params.heroEquipExploreId then
         heroEquipExploreId = params.heroEquipExploreId
      end

      if params.medalData then
         medalData = params.medalData
      end
    end

    -- if raidType == 0 then
    --     eachLineNum = 5
    -- end
    
    if isElite and elitePointVoApi then
      local leftNum=elitePointVoApi:getEliteBattleNum()
      if leftNum < continueRaidNum then
          continueRaidNum = leftNum
      end
      local needEnergy = 2
      if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.consumeEnergy then
          needEnergy = elitePointCfg.commonCfg.consumeEnergy
      end
      local energy=playerVoApi:getEnergy()
      energy = math.floor(energy/needEnergy)
      if energy < continueRaidNum then
          continueRaidNum = energy
      end
    elseif heroEquipExploreId ~= nil and heroEquipChallengeVoApi then
        local chapterId,pointId=heroEquipChallengeVoApi:getChapterIdByPointId(heroEquipExploreId)

        --curNum 当前关卡剩余可攻打次数
        local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(chapterId,pointId)
        if curNum < continueRaidNum then
          continueRaidNum = curNum
        end

        local needEnergy = 2
        if hChallengeCfg and hChallengeCfg.useEnergy then
            needEnergy = hChallengeCfg.useEnergy
        end
        local energy=playerVoApi:getEnergy()
        energy = math.floor(energy/needEnergy)--得到当前能量最多支持扫荡的次数
        if energy < continueRaidNum then
          continueRaidNum = energy
        end
    elseif medalData ~= nil and medalVoApi then
        local leftTimes = medalVoApi:getLeftFuBenNum()
        if leftTimes < continueRaidNum then
          continueRaidNum = leftTimes
        end
    else
        local energy=playerVoApi:getEnergy()
        if energy < continueRaidNum then
            continueRaidNum = energy
        end
    end

    

    local function touchHander()
    
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 2, 1),touchHander)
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
    
    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width - 4,self.bgSize.height - 60 - 120))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setIsSallow(false)
    tvBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
    self.bgLayer:addChild(tvBg,1)
    
    local lbSize=G_getLS(20, 18)
    local tvY = 125
    local tvWidth=size.width-60
    local tvHeight=size.height - tvY - 65
    local contentLb
    local cellHeight=0
    local cellWidth=tvWidth
    self.message=nil
    local isMoved=false
    local showNum = 1
    local maxShowNum = 0
    if type(content)=="table" then
        self.message={}
        if isOneByOne==true then
            local msg=content[1] or ""
            if type(msg)=="table" then
                local msgHeight=0
                for k,v in pairs(msg) do
                    if v then
                      if type(v) == "table"  then
                        msgHeight=msgHeight+math.ceil(SizeOfTable(v)/eachLineNum)*100
                      elseif v ~="" then
                        contentLb=GetTTFLabelWrap(v,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        msgHeight=msgHeight+contentLb:getContentSize().height
                      end
                    end
                end
                table.insert(self.message,{msg=msg,height=msgHeight+10})
            else
                contentLb=GetTTFLabelWrap(msg,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                table.insert(self.message,{msg=msg,height=contentLb:getContentSize().height+10})
            end
        else
            for k,v in pairs(content) do--第一层
              local msg=v or ""
              if type(msg)=="table" then
                  local msgHeight=0
                  for k,v in pairs(msg) do
                      if v then
                        if type(v) == "table"  then
                          msgHeight=msgHeight+math.ceil(SizeOfTable(v)/eachLineNum)*100
                        elseif v ~="" then
                          contentLb=GetTTFLabelWrap(v,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                          msgHeight=msgHeight+contentLb:getContentSize().height
                        end
                      end
                  end
                  table.insert(self.message,{msg=msg,height=msgHeight+10})
              else
                  contentLb=GetTTFLabelWrap(msg,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                  table.insert(self.message,{msg=msg,height=contentLb:getContentSize().height+10})
              end
            end
        end
        maxShowNum = SizeOfTable(content)
    else
        self.message=content
        contentLb=GetTTFLabelWrap(self.message,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        cellHeight=contentLb:getContentSize().height+300
    end

    if cellHeight>2048 then
        cellHeight=2048
    end
    
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if self.message and type(self.message)=="table" then
                return #self.message
            else
                return 1
            end
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize
            if self.message and type(self.message)=="table" and self.message[idx+1] then
                tmpSize=CCSizeMake(cellWidth,(self.message[idx+1].height or 0))
            else
                tmpSize=CCSizeMake(cellWidth,cellHeight)
            end
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local color=G_ColorWhite
            if lbColor then
                if type(lbColor)=="table" and SizeOfTable(lbColor)>0 and lbColor[idx+1] then
                    color=lbColor[idx+1]
                else
                    color=lbColor
                end
            end

            if type(self.message)=="table" then
                local msg=""
                local height=0
                if self.message[idx+1] then
                    msg=self.message[idx+1].msg
                    height=self.message[idx+1].height
                end
                if type(msg)=="table" then
                    local msgHeight=0
                    local beginH = height
                    for k,v in pairs(msg) do
                        if v then
                          if type(v) == "table" then
                            for k1,v1 in pairs(v) do
                              local icon,iconScale
                              if v1.type == "egg" then
                                if G_isArab() == true then
                                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
                                else
                                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
                                end
                                icon = CCSprite:createWithSpriteFrameName(v1.pic)
                                icon:setScale(0.6)
                                iconScale=0.6
                              elseif v1.type == "zongzizuozhan" then
                                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acDragonBFImages.plist")
                                icon = CCSprite:createWithSpriteFrameName(v1.pic)
                                icon:setScale(1)
                                iconScale=1
                              else
                                -- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end

                                icon,iconScale=G_getItemIcon(v1,80,true,layerNum,checkTvScroll)
                                icon:setTouchPriority(-(layerNum-1)*20-3)
                              end
                              
                              icon:setAnchorPoint(ccp(0.5,0.5))
                              local iconX = 70 + ((k1%eachLineNum)-1)*100
                              if k1%eachLineNum == 0 then
                                iconX = 70 + (eachLineNum-1)*100
                              end
                              icon:setPosition(iconX,height - math.ceil(k1/eachLineNum)*100 + 20)
                              cell:addChild(icon)

                              local num = GetTTFLabel("x"..FormatNumber(v1.num),22/iconScale)
                              num:setAnchorPoint(ccp(1,0))
                              num:setPosition(icon:getContentSize().width-5,5)
                              icon:addChild(num)
                            end
                            beginH = beginH - math.ceil(SizeOfTable(v)/eachLineNum)*100
                          elseif v~="" then
                            local contentLb1=GetTTFLabelWrap(v,lbSize,CCSizeMake(tvWidth,height+100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            contentLb1:setAnchorPoint(ccp(0,1))

                            -- local diffHeight=0
                            -- if k==1 then
                            -- else
                            --     for i=1,(k-1) do
                            --         if type(msg[i])== "table" then
                            --           diffHeight=diffHeight+math.ceil(SizeOfTable(msg[i])/eachLineNum)*100
                            --         else
                            --           local contentLb2=GetTTFLabelWrap(msg[i],lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            --           diffHeight=diffHeight+contentLb2:getContentSize().height
                            --         end
                            --     end
                                
                            -- end

                            contentLb1:setPosition(0,beginH)
                            cell:addChild(contentLb1,1)
                            if color and type(color)=="table" and SizeOfTable(color)>0 then
                                contentLb1:setColor(color[k])
                            end

                            beginH = beginH - G_getH(contentLb1) - 5
                          end
                        end
                    end
                else
                    local contentLb1=GetTTFLabelWrap(msg,lbSize,CCSizeMake(tvWidth,height+100),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    contentLb1:setAnchorPoint(ccp(0,1))
                    contentLb1:setPosition(0,height)
                    cell:addChild(contentLb1,1)
                    contentLb1:setColor(color)
                end
            else
                local contentLb1=GetTTFLabelWrap(self.message,lbSize,CCSizeMake(tvWidth,cellHeight),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                contentLb1:setAnchorPoint(ccp(0,1))
                contentLb1:setPosition(0,cellHeight)
                cell:addChild(contentLb1,1)
                contentLb1:setColor(color)
            end

            --关卡扫荡显示分割线
            if raidType == 1 or raidType == 0 then
              if showNum ~= maxShowNum then
                local lineSp = CCSprite:createWithSpriteFrameName("LineEntity.png");
                lineSp:setAnchorPoint(ccp(0.5,0));
                lineSp:setPosition(cellWidth/2,5)
                lineSp:setScaleY(3)
                lineSp:setScaleX((self.bgLayer:getContentSize().width-20)/lineSp:getContentSize().width)
                cell:addChild(lineSp)
              end
              showNum = showNum+1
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
    self.tv:setPosition(ccp(60/2,tvY))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    self.refreshData.tableView = self.tv

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function () end)
    bottomforbidSp:setContentSize(CCSize(size.width,130))
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-4)
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setOpacity(0)
    dialogBg:addChild(bottomforbidSp)
    
    local isEnd=true
    --关卡扫荡添加继续扫荡按钮
    local continueItem,continueMenu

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
                self:close()
            elseif isEnd==false then
                if self and self.bgLayer and self.tv then
                    self.bgLayer:stopAllActions()
                    if type(content)=="table" then
                        self.message={}
                        for k,v in pairs(content) do
                          if type(v) == "table" then
                              local msgHeight=0
                              for k1,v1 in pairs(v) do
                                  if type(v1) == "table"  then
                                    msgHeight=msgHeight+math.ceil(SizeOfTable(v1)/eachLineNum)*100
                                  elseif v1 ~="" then
                                    contentLb=GetTTFLabelWrap(v1,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                    msgHeight=msgHeight+contentLb:getContentSize().height
                                  end 
                              end
                              table.insert(self.message,{msg=v,height=msgHeight+10}) 
                          else
                            contentLb=GetTTFLabelWrap(v,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            table.insert(self.message,{msg=v,height=contentLb:getContentSize().height+10})
                          end
                        end
                    else
                        self.message=content
                    end
                    maxShowNum = SizeOfTable(self.message)
                    showNum = 1
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    recordPoint.y=0
                    self.tv:recoverToRecordPoint(recordPoint)
                    tolua.cast(self.sureRaidBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                    if continueItem and continueMenu then
                      self.sureMenu:setPosition(ccp(size.width/2 - 125,65))
                      continueItem:setEnabled(true)
                      continueMenu:setVisible(true)
                    end
                end
                isEnd=true
            end
    end

    self.sureRaidBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,getlocal("ok"),20,11)
    self.sureMenu=CCMenu:createWithItem(self.sureRaidBtn)
    self.sureMenu:setPosition(ccp(size.width/2,65))
    self.sureMenu:setTouchPriority(-(layerNum-1)*20-5)
    dialogBg:addChild(self.sureMenu)
    if raidType == 1 then
        if continueRaidNum > 0 and repairType ~= nil then
          --继续扫荡
          local function continueHandler()
               PlayEffect(audioCfg.mouseClick)
               if callBackHandler~=nil then
                  callBackHandler(continueRaidNum,repairType,isElite,heroEquipExploreId,medalData)
               end
               self:close()
          end
          continueItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",continueHandler,nil,getlocal("challenge_raid_continue",{continueRaidNum}),20)
          continueMenu=CCMenu:createWithItem(continueItem)
          continueMenu:setPosition(ccp(size.width/2 + 125,65))
          continueMenu:setTouchPriority(-(layerNum-1)*20-5)
          dialogBg:addChild(continueMenu)
          continueItem:setEnabled(false)
          continueMenu:setVisible(false)
        end
    end


    if isOneByOne == true and SizeOfTable(content)>1 then
      --之前补给线扫荡不支持立即完成，现在修改成立即完成
      -- if raidType == 1 then
        isEnd=false
        tolua.cast(self.sureRaidBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("gemCompleted"))
      -- else
      --    self.sureRaidBtn:setEnabled(false)
      -- end
    else
      if continueMenu and continueItem then
        self.sureMenu:setPosition(ccp(size.width/2 - 125,65))
        continueItem:setEnabled(true)
        continueMenu:setVisible(true)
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
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))


    if isOneByOne==true and type(content)=="table" then
        if SizeOfTable(content)>1 then
            local acArr=CCArray:create()
            for k,v in pairs(content) do
                if k>1 then
                    local function showNextMsg()
                        if self and self.tv then
                            if type(v)=="table" then
                                local msgHeight=0
                                for m,n in pairs(v) do
                                    if n then
                                      if type(n) == "table"  then
                                        msgHeight=msgHeight+math.ceil(SizeOfTable(n)/eachLineNum)*100
                                      elseif n~="" then
                                        contentLb=GetTTFLabelWrap(n,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                        msgHeight=msgHeight+contentLb:getContentSize().height
                                      end
                                    end
                                end
                                table.insert(self.message,{msg=v,height=msgHeight+10})
                            else
                                contentLb=GetTTFLabelWrap(v,lbSize,CCSizeMake(tvWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                table.insert(self.message,k,{msg=v,height=contentLb:getContentSize().height+10})
                            end

                            self.tv:insertCellAtIndex(k-1)

                            if k==SizeOfTable(content) then
                              if raidType == 1 then
                                  tolua.cast(self.sureRaidBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                                  isEnd=true
                                  --关卡扫荡添加继续扫荡按钮
                                  if continueRaidNum > 0 and repairType ~= nil then
                                    self.sureMenu:setPosition(ccp(size.width/2 - 100,65))
                                    continueItem:setEnabled(true)
                                    continueMenu:setVisible(true)
                                  end
                              elseif raidType == 0 then
                                  tolua.cast(self.sureRaidBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ok"))
                                  isEnd=true
                              else
                                  self.sureRaidBtn:setEnabled(true)
                              end
                            end
                            if k==SizeOfTable(content) then
                                
                            end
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

end

function smallDialog:initSure(bgSrc,size,fullRect,inRect,title,content,isuseami,layerNum,lbColor,callBackHandler,type,isShowClose)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHander()
    
    end
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(540, 360)
    inRect = CCRect(266, 60, 1, 1)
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

    if isShowClose==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
        local closeBtnItem
        local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
        closeBtnItem:setPosition(0,0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))

        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
        dialogBg:addChild(self.closeBtn)
    end

    local titleLb=GetTTFLabel(title,22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-27))
    dialogBg:addChild(titleLb)

    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSizeMake(size.width-20,size.height-190))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(10,120))
    
    local contentLb=GetTTFLabelWrap(content,G_textSize,CCSize(size.width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    contentLb:setAnchorPoint(ccp(0.5,0.5))
    contentLb:setPosition(ccp(size.width/2,200))
    dialogBg:addChild(contentLb)
    if lbColor~=nil then
        contentLb:setColor(lbColor)
    end
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",cancleHandler,2,getlocal("ok"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(sureMenu)

    -- if type and type==1 then
    --     if playerVoApi.getServerWarTeamUsegems then
    --         local serverWarTeamUsegems=playerVoApi:getServerWarTeamUsegems()
    --         if serverWarTeamUsegems and serverWarTeamUsegems>0 then
    --             local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
    --             goldIcon:setAnchorPoint(ccp(0.5,0.5))
    --             goldIcon:setPosition(ccp(size.width/2-50,150))
    --             dialogBg:addChild(goldIcon)

    --             local gemsLb=GetTTFLabel(serverWarTeamUsegems,30)
    --             gemsLb:setAnchorPoint(ccp(0.5,0.5))
    --             gemsLb:setPosition(ccp(size.width/2+30,150))
    --             dialogBg:addChild(gemsLb)
    --             gemsLb:setColor(G_ColorYellowPro)
    --         end
    --     end
    -- end
    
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

--bgSrc:9宫格背景图片 size:对话框大小     closeFunc:关闭面板的回调函数 istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画
function smallDialog:initShowBuilding(bgSrc,size,fullRect,inRect,closeFunc,istouch,isuseami,layerNum)
    self.isTouch=istouch
    self.isUseAmi=isuseami
      local function tmpFunc()
      
      end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    self.bgLayer:setContentSize(size)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(size.width - 30,size.height - 23)
    self.closeBtnItem = closeBtnItem

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(- (layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(self.closeBtn)

    self:show()

    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
            if closeFunc then
              closeFunc()
            end
        end
      
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
  
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    return self.dialogLayer,self.bgLayer
    

end

--bgSrc:9宫格背景图片 size:对话框大小     tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 isRichLabel:是否使用变色label
function smallDialog:init(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textTab,textSize,textColorTab,title,isUseSize, isRichLabel,labScale)
  -- if G_isShowRichLabel()==false then
  --   isRichLabel=nil
  -- end
    if labScale==nil then
      labScale=1
    end
    self.isTouch=istouch
    self.isUseAmi=isuseami
      local function tmpFunc()
      
      end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    
-- 计算lable     
    local sizeLb=0;
    local textWrapNum = (size.width-textSize)/textSize

    
    for k,v in pairs(textTab) do
                
        --local lable = GetTTFLabel(v,textSize);
        --[[
        local heightNum = lable:getContentSize().width/((textWrapNum-1)*textSize)+2
        if lable:getContentSize().width>460 then
                 
            label=nil
            lable = GetTTFLabelWrap(v,textSize,CCSize((textWrapNum-1)*textSize,heightNum*textSize),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        
        end
        ]]
        local textWidth = 440
        if isUseSize~=nil and isUseSize == true then
            textWidth = size.width - 40
        end
        local lable=nil
        local purStr = nil
        local sizeLable = nil
        if isRichLabel~=nil then
          -- 返回label和纯字符串（计算label的height）
          lable,lbHeight=G_getRichTextLabel(v,colorTab,textSize,textWidth/labScale,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
          sizeLable = lable
          

        else        
          lable = GetTTFLabelWrap(v,textSize,CCSize(textWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
          sizeLable = lable
        end

        if G_isShowRichLabel()==true and isRichLabel~=nil then
          lable:setAnchorPoint(ccp(0,1));
          lable:setPosition(ccp(30,sizeLb+30+sizeLable:getRichTextHeight()*labScale));
          sizeLb = sizeLb+sizeLable:getRichTextHeight()*labScale;
          lable:setScale(labScale)
        else
          if textColorTab~=nil then
              if textColorTab[k]~= nil then
                  lable:setColor(textColorTab[k])
              else
                  lable:setColor(G_textColor)   
              
              end
          end
          lable:setAnchorPoint(ccp(0,0));
          lable:setPosition(ccp(30,sizeLb+30));
          sizeLb = sizeLb+sizeLable:getContentSize().height;
        end
        
        self.bgLayer:addChild(lable,2);
    end 

    if title~=nil and title ~= "" then

        local fontSize = G_t9
        if G_getCurChoseLanguage() =="fr" then
            fontSize = G_t9
        elseif G_getCurChoseLanguage() =="ru" then
            fontSize = G_t9
        end

        local titleLb = GetTTFLabel(title, fontSize)
        -- titleLb:setColor(G_ColorYellowPro)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(250, sizeLb+90))
        self.bgLayer:addChild(titleLb)

        local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
        lineSprite:setPosition(ccp(250,sizeLb+50))
        self.bgLayer:addChild(lineSprite,2)
        lineSprite:setScaleX(500/lineSprite:getContentSize().width)
        sizeLb=sizeLb+100
    end
    print(sizeLb)
    local bgLayerSize =CCSizeMake(500,sizeLb+50)
    if isUseSize~=nil and isUseSize == true then
        bgLayerSize =CCSizeMake(size.width,sizeLb+50)
    end
    self.bgLayer:setContentSize(bgLayerSize)
    self:show()


    
    
        local function touchDialog()
            if self.isTouch~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
          
        end
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
        touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
        local rect=CCSizeMake(640,G_VisibleSizeHeight)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(180)
        touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
        self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    return self.dialogLayer
    
end

function smallDialog:initInfo(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,textSize,infoTab,cellSize)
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

  local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(infoTab)
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(100,100)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local tab = infoTab[idx+1]
            local icon = CCSprite:createWithSpriteFrameName(tab[1])
            icon:setScale(2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(10,cell:getContentSize().height/2))
            cell:addChild(icon)

            local label = GetTTFLabel(tab[2],25)
            label:setAnchorPoint(ccp(0,0.5))
            cell:addChild(label)
            label:setPosition(100,cell:getContentSize().height/2)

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
    local tv=LuaCCTableView:createWithEventHandler(hd,cellSize,nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(10,30))
    tv:setTableViewTouchPriority(-(layerNum-1)*20-6)
    tv:setMaxDisToBottomOrTop(100)
    self.bgLayer:addChild(tv,1)


    
  local function touchDialog()
      if self.isTouch~=nil then
          PlayEffect(audioCfg.mouseClick)
          self:close()
      end          
  end
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
  touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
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
  return self.dialogLayer
end


--bgSrc:9宫格背景图片 size:对话框大小    tmpFunc:nil istouch:点击屏幕任意位置关闭 isuseami:是否有弹板动画 heroVo：英雄信息
function smallDialog:initHeroInfo(bgSrc,size,fullRect,inRect,tmpFunc,istouch,isuseami,layerNum,heroVo,textSize,textColorTab,title,isUseSize)
    
    self.isTouch=istouch
    self.isUseAmi=isuseami
      local function tmpFunc()
      
      end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    local iconSp = heroVoApi:getHeroIcon(heroVo.hid, heroVo.productOrder, false)
    self.bgLayer:addChild(iconSp)
    iconSp:setPosition(ccp(120,size.height-110))
    iconSp:setScale(0.9)


    local heroNameLable = GetTTFLabel(heroVoApi:getHeroName(heroVo.hid), 30)
    self.bgLayer:addChild(heroNameLable)
    heroNameLable:setAnchorPoint(ccp(0, 0))
    heroNameLable:setPosition(ccp(240, size.height-90))
    heroNameLable:setColor(heroVoApi:getHeroColor(heroVo.productOrder))

  
--[[]
    local heroCountry = GetTTFLabelWrap(getlocal("nation_of_hero", {heroVoApi:getHeroNation(heroVo.hid)}), 25,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    heroCountry:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(heroCountry)
    heroCountry:setPosition(ccp(240, size.height-60-45-45))
    
    if G_getCurChoseLanguage() =="ja" then
        heroCountry:setVisible(false)
    end
    
--]]
    local function click(hd,fn,idx)
           
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),click)
    backSprie:ignoreAnchorPointForPosition(false);
    backSprie:setContentSize(CCSize(430, size.height-220))
    backSprie:setAnchorPoint(ccp(0,0));
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:addChild(backSprie)
    backSprie:setPosition(ccp(35, 30))

    local backSprieSize = backSprie:getContentSize()
  

    local heroDesTitle = GetTTFLabel(getlocal("story_of_hero"), 25)
    backSprie:addChild(heroDesTitle)
    heroDesTitle:setPosition(backSprieSize.width/2, backSprieSize.height-27)
    heroDesTitle:setColor(G_ColorYellowPro)

    local lable = GetTTFLabelWrap(heroVoApi:getHeroDes(heroVo.hid),25,CCSize(400, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    backSprie:addChild(lable)
    lable:setPosition(ccp(15, backSprieSize.height-47))
    lable:setAnchorPoint(ccp(0, 1))
        

    self.bgLayer:setContentSize(size)
    self:show()
    
        local function touchDialog()
            if self.isTouch~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
          
        end
        -- 这个是弹出的透明层
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
        touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
        local rect=CCSizeMake(640,G_VisibleSizeHeight)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(180)
        touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
        self.dialogLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    return self.dialogLayer
    

end

-- bgSrc:9宫格背景图片 size:对话框大小 callBack:确定回调函数 textContnt:文字内容 textSize:字体大小
-- 旧版
function smallDialog:initTipsDialog(bgSrc,size,fullRect,inRect,textContnt,textSize,bgPoint,bottomStr,layerNum,fixH)
    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",CCRect(115, 15, 1, 1),tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size

    --local lable = GetTTFLabelWrap(textContnt,textSize,CCSizeMake(size.width-60,size.height-60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --lable:setPosition(getCenterPoint(self.bgLayer));


    -- 计算lable     
    local textWrapNum = 450/textSize
    local lable = GetTTFLabel(textContnt,textSize);
    
    local heightNum = lable:getContentSize().width/((textWrapNum-2)*textSize)+1
    heightNum=heightNum+1
    if lable:getContentSize().width>450 then
        label=nil
        local textAlignment = kCCTextAlignmentLeft
        if G_getCurChoseLanguage()=="fr" then
            textAlignment = kCCTextAlignmentCenter
        end
        lable = GetTTFLabelWrap(textContnt,textSize,CCSize(450,0),textAlignment,kCCVerticalTextAlignmentCenter)
    end
    lable:setAnchorPoint(ccp(0.5,0.5));
    local layerHeight
    if G_isIOS()==true then
        layerHeight =100-textSize+textSize*(heightNum-1)
    else
        layerHeight =110-textSize+textSize*(heightNum)
    end
    local bgWidth = G_VisibleSizeWidth - 50
    if fixH then
        layerHeight = self.bgSize.height
    end

    self.bgLayer:setContentSize(CCSize(bgWidth,layerHeight))
    

    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(bgWidth/lineTop:getContentSize().width)
    lineTop:setPosition(bgWidth/2, self.bgLayer:getContentSize().height)
    self.bgLayer:addChild(lineTop)

    if bottomStr and bottomStr~="" then
      local bottomLb = GetTTFLabel(bottomStr, 22)
      bottomLb:setColor(G_ColorEquipBlue)
      bottomLb:setAnchorPoint(ccp(0.5,1))
      bottomLb:setPosition(ccp(bgWidth*0.5,self.bgLayer:getContentSize().height-5))
      self.bgLayer:addChild(bottomLb)
    end

    local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineButtom:setScaleX(bgWidth/lineButtom:getContentSize().width)
    lineButtom:setPosition(bgWidth/2,0)
    self.bgLayer:addChild(lineButtom)

    -- local particle = CCParticleSystemQuad:create("boatImage/tips.plist")
    -- particle:setAnchorPoint(ccp(0.5,0.5))
    -- particle:setPosition(-200,self.bgLayer:getContentSize().height/2)
    -- self.bgLayer:addChild(particle)
    -- local moveTo = CCMoveTo:create(0.8,ccp(self.bgLayer:getContentSize().width+200,self.bgLayer:getContentSize().height/2))
    -- local function removeParticle()
    --   particle:stopAllActions()
    --   particle:removeFromParentAndCleanup(true)
    --   particle = nil
    -- end
    -- local delay = CCDelayTime:create(0.3)
    -- local removeFun = CCCallFuncN:create(removeParticle)
    -- local acArr = CCArray:create()
    -- acArr:addObject(moveTo)
    -- acArr:addObject(delay)
    -- acArr:addObject(removeFun)
    -- local seq = CCSequence:create(acArr)
    -- particle:runAction(seq)

    --self.bgLayer:setContentSize(CCSize(611,lable:getContentSize().height+80))
    lable:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2));
    self.bgLayer:addChild(lable,1);
    self.bgLayer:setIsSallow(false);
    self.dialogLayer:addChild(self.bgLayer,1);
    sceneGame:addChild(self.dialogLayer, layerNum or 50)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 + 180))
    if bgPoint~=nil then
      self.bgLayer:setPosition(bgPoint)
    end
    self.bgLayer:setScale(0)
    self.bgLayer:setOpacity(180)
    --base:addTipsQueue(self)

    self:showTips()

end

-- awardTb要显示的奖励列表  titleStr标题文字
function smallDialog:initGetRewardDialog(awardTb,titleStr)
    local function tmpFunc()
      
    end
    local rrect=CCRect(115, 15, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",rrect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    

    local delW = 50
    local bgWidth = G_VisibleSizeWidth - delW

    local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")

    local bgHeight = 10 + titleBg:getContentSize().height--10是标题下留的空隙
    

    local showRtb = {}

    local iconSize = 70 -- 图标大小（统一)
    local iconX = 100--图标左侧的空隙
    local iconX_show = iconX + iconSize/2
    local numW = 180 -- 数量的宽度
    local iconToName = 20 -- 图标和文字之间的空间
    local NameToNum = 20 -- 图标和文字之间的空间

    local equipColorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}

    for k,v in pairs(awardTb) do
      if v then
        local icon = G_getItemIcon(v,iconSize)
        icon:setAnchorPoint(ccp(0.5,0.5))
        local nameLb=GetTTFLabelWrap(v.name,G_getLS(25,20),CCSizeMake(bgWidth-iconX-iconSize-iconToName-numW-NameToNum,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))

        local numLb=GetTTFLabelWrap("x"..v.num,G_getLS(25,20),CCSizeMake(numW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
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
    self.bgSize=CCSize(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)

    local titleY = self.bgLayer:getContentSize().height - titleBg:getContentSize().height/2
    titleBg:setPosition(bgWidth/2,titleY)
    self.bgLayer:addChild(titleBg)

    local iconStartY = self.bgLayer:getContentSize().height - 10 - titleBg:getContentSize().height
    
    local line1 = CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
    line1:setScaleY(1.5)
    line1:setScaleX((bgWidth-80)/line1:getContentSize().width)
    line1:setPosition(bgWidth/2, iconStartY)
    self.bgLayer:addChild(line1)

    for k,v in pairs(showRtb) do
        local icon = tolua.cast(v[1],"CCSprite")
        local nameLb = tolua.cast(v[2],"CCLabelTTF")
        local numLb = tolua.cast(v[3],"CCLabelTTF")
        local addH = tonumber(v[4])
        icon:setPosition(iconX_show,iconStartY - addH/2)
        nameLb:setPosition(iconX+iconSize+iconToName,iconStartY - addH/2)
        numLb:setPosition(bgWidth-numW,iconStartY - addH/2)
        iconStartY = iconStartY - addH
        self.bgLayer:addChild(icon)
        self.bgLayer:addChild(nameLb)
        self.bgLayer:addChild(numLb)

        local line = CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
        line:setScaleY(1.5)
        line:setScaleX((bgWidth-80)/line:getContentSize().width)
        line:setPosition(bgWidth/2, iconStartY)
        self.bgLayer:addChild(line)
    end
    
    local title
    if titleStr then
       title = titleStr
    else
       title = getlocal("huode")
    end
    local titleLb=GetTTFLabel(title,28)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(bgWidth/2,titleY)
    self.bgLayer:addChild(titleLb)

    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(bgWidth/lineTop:getContentSize().width)
    lineTop:setPosition(bgWidth/2, self.bgLayer:getContentSize().height)
    self.bgLayer:addChild(lineTop)


    local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineButtom:setScaleX(bgWidth/lineButtom:getContentSize().width)
    lineButtom:setPosition(bgWidth/2,0)
    self.bgLayer:addChild(lineButtom)

    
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
        self.bgLayer:runAction(seq)
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(false)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    self.dialogLayer:setVisible(false)

    -- 显示滑动光效果
    local function showSlideLight()
        -- 顶部滑动光
        local lightUpSp = CCSprite:create("public/slideLight.jpg")
        if lightUpSp~=nil then
            -- 上部滑动光
            lightUpSp:setAnchorPoint(ccp(0.5,0.5))
            lightUpSp:setPosition(ccp(-lightUpSp:getContentSize().width/2,self.bgLayer:getContentSize().height))
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lightUpSp:setBlendFunc(blendFunc)
            self.bgLayer:addChild(lightUpSp,20000)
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
            lightBottomSp:setPosition(ccp(self.bgLayer:getContentSize().width+lightBottomSp:getContentSize().width/2,0))
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lightBottomSp:setBlendFunc(blendFunc)
            self.bgLayer:addChild(lightBottomSp,20000)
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

    local function delayFun()
          -- self:show()
          self:showTips()
          self.dialogLayer:setVisible(true)  
          showSlideLight()
    end
    local delay = CCDelayTime:create(0.2)
    local CCCallFunc = CCCallFuncN:create(delayFun)
    local seq = CCSequence:createWithTwoActions(delay,CCCallFunc)
    self.dialogLayer:runAction(seq)
end
--显示面板,加效果
function smallDialog:showTips()

    local function realClose()
        base:playNextTip()
        return self:realClose()
    end
    base:removeFromNeedRefresh(self) --停止刷新
    local fc= CCCallFunc:create(realClose)
    local delayTime = CCDelayTime:create(1.5);
    local scale1=CCScaleTo:create(0.1,1.3)
    local scale2=CCScaleTo:create(0.1,1)

    -- 旧电视机关机效果
    local carray1=CCArray:create()
    local scale3 = CCScaleTo:create(0.1,1,0.01)
    local scale4 = CCScaleTo:create(0.1,0.01,0.01)
    carray1:addObject(scale3)
    carray1:addObject(scale4)
    local spa2=CCSequence:create(carray1)


    local acArr=CCArray:create()
    acArr:addObject(scale1)
    acArr:addObject(scale2)
    acArr:addObject(delayTime)
    acArr:addObject(spa2)
    acArr:addObject(fc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function smallDialog:initTaskDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textTab,textSize,itemTab,textColorTab,ifDaily,isLocalName)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    
    local isMoved=false
    local sizeLb=0
    if ifDaily then
        if ifDaily==1 then
            sizeLb=200
            if itemTab and itemTab.pic and itemTab.desc then
                local width = 30
                local height = sizeLb-120
                local icon = CCSprite:createWithSpriteFrameName(itemTab.pic)
                icon:setAnchorPoint(ccp(0,0))
                icon:setPosition(ccp(width,height))
                self.bgLayer:addChild(icon,1)
                if icon:getContentSize().width>100 then
                    icon:setScaleX(100/150)
                    icon:setScaleY(100/150)
                end

                local txtSize = 25
                local descLable = GetTTFLabelWrap(getlocal(itemTab.desc),txtSize,CCSize(15*txtSize,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                descLable:setAnchorPoint(ccp(0,0))
                descLable:setPosition(ccp(width+105,height))
                self.bgLayer:addChild(descLable,1)
            end
        
            local function clickAreaHandler()
            end
            local selectSp=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),clickAreaHandler)
            --selectSp:setAnchorPoint(ccp(0.5,0.5))
            selectSp:setAnchorPoint(ccp(0,0))
            selectSp:setTouchPriority(0)
            selectSp:setIsSallow(false)
            --selectSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height/2))
            selectSp:setPosition(ccp(-3,-3))
            selectSp:setContentSize(CCSizeMake(self.bgSize.width+56,self.bgSize.height-60))
            self.bgLayer:addChild(selectSp,10)
        
            local fadeOut=CCTintTo:create(0.5,150,150,150)
            local fadeIn=CCTintTo:create(0.5,255,255,255)
            local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
            selectSp:runAction(CCRepeatForever:create(seq))
        elseif ifDaily==2 then
            local itemNum=SizeOfTable(itemTab)
            local cellHeight=85
            local cellWidth=self.bgSize.width-20
            
            local tvHeight=550
            sizeLb=sizeLb+tvHeight
            local function tvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    local num=math.ceil(itemNum/2)
                    return num
                elseif fn=="tableCellSizeForIndex" then
                    --local cellWidth=self.bgLayer:getContentSize().width-50
                    --local cellHeight=110
                    local tmpSize=CCSizeMake(cellWidth,cellHeight)
                    return  tmpSize
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()

                    local index=idx*2
                    for k=1,2 do
                        local width=(k-1)*240
                        local height=0
                        local v=itemTab[index+k]
                        if v and v.pic and v.name and v.num then
                            --local width = 30+((k-1)%2)*250
                            --local height = sizeLb-(math.floor((k+1)/2))*60
                            local icon = CCSprite:createWithSpriteFrameName(v.pic)
                            icon:setAnchorPoint(ccp(0,0))
                            icon:setPosition(ccp(width,height))
                            cell:addChild(icon,1)
                            local scaleX=1
                            local scaleY=1
                            local scaleNum=0.8
                            if icon:getContentSize().width>100 then
                                scaleX=100/150*scaleNum
                                scaleY=100/150*scaleNum
                            else
                                scaleX=scaleNum
                                scaleY=scaleNum
                            end
                            icon:setScaleX(scaleX)
                            icon:setScaleY(scaleY)
                            width=width+icon:getContentSize().width*scaleX
                            height=height+10
                    
                            local nameLable = GetTTFLabelWrap(v.name,textSize,CCSizeMake(textSize*6,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            nameLable:setAnchorPoint(ccp(0,0))
                            nameLable:setPosition(ccp(width+5,height+textSize*1.5))
                            cell:addChild(nameLable,1)

                            local numLable = GetTTFLabel("x"..v.num,textSize)
                            numLable:setAnchorPoint(ccp(0,0))
                            numLable:setPosition(ccp(width+5,height))
                            cell:addChild(numLable,1)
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
            --local cellWidth=self.bgLayer:getContentSize().width-100
            local hd= LuaEventHandler:createHandler(tvCallBack)
            local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,tvHeight),nil)
            tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
            tableView:setPosition(ccp(35,20))
            self.bgLayer:addChild(tableView,2)
            tableView:setMaxDisToBottomOrTop(120)
        end
    else
        sizeLb=sizeLb+(math.ceil(SizeOfTable(itemTab)/2)+1)*120-90
        for k,v in pairs(itemTab) do
            if v and v.pic and v.name and v.num then
                local width = 30+((k-1)%2)*250
                local height = sizeLb-(math.floor((k+1)/2))*120
                local icon = CCSprite:createWithSpriteFrameName(v.pic)
                icon:setAnchorPoint(ccp(0,0))
                icon:setPosition(ccp(width,height))
                self.bgLayer:addChild(icon,1)
                if icon:getContentSize().width>100 then
                    icon:setScaleX(100/150)
                    icon:setScaleY(100/150)
                end

                local nameStr
                if isLocalName==true then
                    nameStr=v.name
                else
                    nameStr=getlocal(v.name)
                end
        local posX = width+100+5
        if G_getCurChoseLanguage()=="ar" then
            if k%2==0 then
                posX = posX - 20
            else
                posX = posX - 30
            end
        end

                local nameLable = GetTTFLabelWrap(nameStr,textSize,CCSizeMake(textSize*6,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLable:setAnchorPoint(ccp(0,0.5))
                nameLable:setPosition(ccp(posX,height+75))
                self.bgLayer:addChild(nameLable,1)

                local numLable = GetTTFLabel(v.num,textSize)
                numLable:setAnchorPoint(ccp(0,0))
                numLable:setPosition(ccp(width+100+5,height+5))
                self.bgLayer:addChild(numLable,1)
            end
        end
    end
    
    local textWrapNum = size.width/textSize

    for k,v in pairs(textTab) do      
        local lable = GetTTFLabel(v,textSize);
        
        local textWidth=textSize*19
        --if lable:getContentSize().width>textWidth then
            local heightNum = math.ceil(lable:getContentSize().width/textWidth)
            lable=nil
            if k==5 and G_isIOS()==false then
                lable = GetTTFLabelWrap(v,textSize,CCSize(textWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            else
                lable = GetTTFLabelWrap(v,textSize,CCSize(textWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end
        --end
        lable:setAnchorPoint(ccp(0,0));
        lable:setPosition(ccp(40,sizeLb));
        self.bgLayer:addChild(lable,2);
        
        if textColorTab~=nil then
            if textColorTab[k]~= nil then
                lable:setColor(textColorTab[k])
            else
                lable:setColor(G_ColorWhite)   
            end
        end
        
        sizeLb = sizeLb+lable:getContentSize().height;
        self.bgLayer:setContentSize(CCSizeMake(550,sizeLb+25))
        
        if ifDaily~=2 and v and string.gsub(v, "%s", "")~="" and k~=SizeOfTable(textTab) then
            local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
            lineSprite:setAnchorPoint(ccp(0.5,0.5))
            lineSprite:setPosition(ccp(self.bgLayer:getContentSize().width/2,sizeLb+textSize/2))
            self.bgLayer:addChild(lineSprite,2)
            lineSprite:setScaleX(0.8)
            lineSprite:setScaleY(0.5)
        end
    end 


    self.bgLayer:setContentSize(CCSizeMake(550,sizeLb+25))
    self:show()

    local function touchDialog()
        if isMoved==false then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    --local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchDialog);
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    --touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    touchDialogBg:setPosition(ccp(0,0))
    --self.bgLayer:addChild(touchDialogBg,1);
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(false)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end


function smallDialog:initRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,textTab,textSize,itemTab,textColorTab,ifDaily)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function tmpFunc()
      
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    local bgWidth = G_VisibleSizeWidth-100
    
    local isMoved=false
    local bgHeight=60--下留40像素,上20像素
    local iconSize = 80 -- 奖励图标大小
    local itemSpace = iconSize + 4 --每种奖励所占高度
    if itemTab and SizeOfTable(itemTab) > 0 then
      bgHeight=bgHeight+SizeOfTable(itemTab)*itemSpace
    end

    local startX = 30
    local startY = 40 + itemSpace/2

    for k,v in pairs(itemTab) do
       if v and v.pic and v.name and v.num then
          local icon = G_getItemIcon(v,iconSize,nil,layerNum + 1)
          icon:setAnchorPoint(ccp(0,0.5))
          icon:setPosition(ccp(startX,startY))
          self.bgLayer:addChild(icon,1)

          local nameLable = GetTTFLabel(v.name.." x "..v.num,textSize)
          nameLable:setAnchorPoint(ccp(0,0.5))
          nameLable:setPosition(ccp(startX+100,startY))
          self.bgLayer:addChild(nameLable,1)

          startY = startY + itemSpace
        end
    end

    for k,v in pairs(textTab) do  
        local lable = GetTTFLabelWrap(v,textSize,CCSize(bgWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        bgHeight = bgHeight+lable:getContentSize().height+10
        lable:setAnchorPoint(ccp(0,1))
        lable:setPosition(ccp(30,bgHeight))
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
        if isMoved==false then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(false)
    self:userHandler()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    
    return self.dialogLayer
end

function smallDialog:showFriendInfoSmallDialog(isMyFriend,callback,bgSrc,size,fullRect,inRect,title,vo,layerNum)
      local sd=smallDialog:new()
      sd:initFriendInfoSmallDialog(isMyFriend,callback,bgSrc,size,fullRect,inRect,title,vo,layerNum)
      return sd
end

--好友info板子
function smallDialog:initFriendInfoSmallDialog(isMyFriend,callback,bgSrc,size,fullRect,inRect,title,vo,layerNum)
  self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    if self.isUseAmi then
        self:show()
    end

    local function touchDialog()
      
    end

    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
  
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,cellClick)
    
    backSprie:setContentSize(CCSizeMake(size.width-20, size.height-260))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,size.height-360))
    dialogBg:addChild(backSprie,1)

  local function close()
        PlayEffect(audioCfg.mouseClick)
    if closeCallBack then
      closeCallBack()
    end
      return self:close()
  end
  local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
  closeBtnItem:setPosition(0,0)
  closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
  self.closeBtn = CCMenu:createWithItem(closeBtnItem)
  self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
  self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
  dialogBg:addChild(self.closeBtn,2)
  
    local titleLb=GetTTFLabel(title,G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height-5-5))
    dialogBg:addChild(titleLb,3)
    titleLb:setColor(G_mainTitleColor)

    if vo.pic then
        -- local photoSp=playerVoApi:getPlayerPhotoSpById(vo.pic)--新版人物头像
        -- local playerPic = CCSprite:createWithSpriteFrameName("Icon_BG.png")
        -- playerPic:setAnchorPoint(ccp(0,1))
        -- playerPic:setPosition(ccp(10,size.height-5))
        -- dialogBg:addChild(playerPic,4)
        
        -- local picSize = playerPic:getContentSize().width
        -- photoSp:setScale((picSize - 10)/photoSp:getContentSize().width)
        -- photoSp:setPosition(getCenterPoint(playerPic))
        -- playerPic:addChild(photoSp)

        -- if vo.pic2 then
        --     local posTb = {ccp(playerPic:getPositionX() + picSize/2,playerPic:getPositionY() - picSize/2),ccp(playerPic:getPositionX(),playerPic:getPositionY())}
        --     playerVoApi:createPhotoOthers(vo.pic2,posTb,playerPic:getContentSize().width,5,dialogBg)
        -- end
        local playerPic = playerVoApi:getPlayerPhotoSpGroup(vo.pic,vo.pic2,"Icon_BG.png",nil,vo.uid)
        playerPic:setAnchorPoint(ccp(0,1))
        playerPic:setPosition(ccp(10,size.height-5))
        dialogBg:addChild(playerPic,4)
    end

    local hSpace=65
    local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSprite:setAnchorPoint(ccp(0.5,0.5))
    lineSprite:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height-2-(hSpace)))
    backSprie:addChild(lineSprite,2)
    lineSprite:setScaleX(0.8)

    local content1=getlocal("player_message_info_name",{vo.nickname,vo.level,playerVoApi:getRankName(vo.rank)})

    local contentLb = GetTTFLabelWrap(content1,G_t5,CCSizeMake(backSprie:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    contentLb:setAnchorPoint(ccp(0,1))
    local height = backSprie:getContentSize().height-20
    contentLb:setPosition(ccp(20,height))
    backSprie:addChild(contentLb,2)

    
    if vo.fc then
      local contentLb = GetTTFLabelWrap(getlocal("player_message_info_power").."    "..FormatNumber(vo.fc),G_t5,CCSizeMake(backSprie:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter);
      contentLb:setAnchorPoint(ccp(0,1))
      local height = backSprie:getContentSize().height-20-((2-1)*hSpace)
      contentLb:setPosition(ccp(20,height))
      backSprie:addChild(contentLb,2)
    end

    -- 是否显示雷达道具按钮
    if bagVoApi:isShowSearchBtn()==true then
        local function showSelectSmallDialog()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            
            bagVoApi:showSelectSearchSmallDialog(vo.nickname,layerNum+1)
        end
        local selectItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",showSelectSmallDialog,101,getlocal("scout_btn"),G_midBtnSize)
        selectItem:setScale(0.6)
        selectMenu=CCMenu:createWithItem(selectItem)
        local height1 = height-selectItem:getContentSize().height/2*0.8+10
        selectMenu:setPosition(ccp(backSprie:getContentSize().width-70,height1))
        selectMenu:setTouchPriority(-(layerNum-1)*20-2)
        backSprie:addChild(selectMenu)
    end

    local function leftHandler()
      local lyNum=layerNum+2
      require "luascript/script/game/scene/gamedialog/emailDetailDialog"
      local td=emailDetailDialog:new(lyNum,nil,nil,vo.nickname,nil,nil,nil,nil,vo.uid)
      local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,layerNum+2)
      sceneGame:addChild(dialog,lyNum)
      self:close()
    end
      
    local leftItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",leftHandler,2,getlocal("email_write"),G_midBtnSize)
    local leftMenu=CCMenu:createWithItem(leftItem);  
    leftMenu:setPosition(ccp(150,size.height-400))
    leftMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(leftMenu)

    local function rightHandler()
      chatVoApi:showChatDialog(layerNum+1,nil,true,vo.nickname,nil,tonumber(vo.uid))
      self:close()
    end
      
    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,getlocal("chat_private"),G_midBtnSize)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(size.width-150,size.height-400))
    rightMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(rightMenu)

    local btnStr=""
    if isMyFriend==true then
       btnStr=getlocal("delFriend")
    else
       btnStr=getlocal("addFriend")
    end

    if tonumber(vo.uid)~=playerVoApi:getUid() then

            local function call( ... )
              callback()
              self:close()
            end

            local callItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",call,2,btnStr,G_midBtnSize)
            local callMenu=CCMenu:createWithItem(callItem);
            callMenu:setPosition(ccp(150,size.height-480))
            callMenu:setTouchPriority(-(layerNum-1)*20-2);
            dialogBg:addChild(callMenu)

     end

    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer

end

--pType 1聊天玩家信息 2自己的基地 3别人的基地 4资源岛 5收藏
function smallDialog:initPlayerInfoSmallDialog(bgSrc,size,fullRect,inRect,leftStr,leftCallBack,rightStr,rightCallBack,title,content,isuseami,layerNum,pType,itemTab,closeCallBack,protected,pic,str3,callBack3,str4,callBack4,rank,serverWarRank,startTime,targetName,theUid)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    if self.isUseAmi then
        self:show()
    else
        table.insert(G_SmallDialogDialogTb,self)
    end

    local function touchDialog()
      
    end

    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local bgSp =CCSprite:createWithSpriteFrameName("newUI_bkg10.png")
    bgSp:setAnchorPoint(ccp(0.5, 1))
    bgSp:setPosition(size.width/2, size.height-50)
    dialogBg:addChild(bgSp)
    
    local capInSet = CCRect(20, 20, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,cellClick)
    if (leftStr and leftCallBack and str3 and callBack3) or (rightStr and rightCallBack and str4 and callBack4) then
        backSprie:setContentSize(CCSizeMake(size.width-20, size.height-260))
    else
        backSprie:setContentSize(CCSizeMake(size.width-20, size.height-180))
    end
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(10,size.height-360))
    backSprie:setOpacity(0)
    dialogBg:addChild(backSprie,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(size.width-30,size.height-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(title,G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-22.5))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb,1)
    -- titleLb:setColor(G_mainTitleColor)
    
    if (pType==1 or pType==2 or pType==3) and pic then
      local photoPic,photoBoxAddTb
      if type(pic) == "table" then
        photoPic = pic[1]
        photoBoxAddTb = {pic[2],pic[3]}
      else
        photoPic = pic
      end
      local playerPic = playerVoApi:getPlayerPhotoSpGroup(photoPic,photoBoxAddTb,"Icon_BG.png",nil,theUid)
      playerPic:setAnchorPoint(ccp(0,1))
      playerPic:setPosition(ccp(10,size.height-5))
      dialogBg:addChild(playerPic,2)
    end

    local hSpace=65
    if content~=nil then
        if pType == 5 then -- 收藏小界面 重写

            local nameLb = GetTTFLabelWrap(content[1][1],content[1][2],CCSizeMake(backSprie:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop);
            nameLb:setPosition(backSprie:getContentSize().width/2,backSprie:getContentSize().height-20)
            backSprie:addChild(nameLb)

            local posSp = CCSprite:createWithSpriteFrameName("ui2022_posFlag.png")
            posSp:setPosition(200,nameLb:getPositionY()-50)
            backSprie:addChild(posSp)

            local posLb = GetTTFLabel(content[2][1],content[2][2])
            posLb:setAnchorPoint(ccp(0,0.5))
            posLb:setPosition(posSp:getPositionX()+posSp:getContentSize().width/2+10,posSp:getPositionY())
            backSprie:addChild(posLb)

            local titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(2,2,1,1),function()end)
            titleBgSp:setContentSize(CCSizeMake(self.bgSize.width-12,130))
            titleBgSp:setAnchorPoint(ccp(0.5,1))
            titleBgSp:setPosition(backSprie:getContentSize().width/2,posLb:getPositionY()-posLb:getContentSize().height/2-45)
            backSprie:addChild(titleBgSp)

            local titleSp = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
            titleSp:setAnchorPoint(ccp(0.5,1))
            titleSp:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height)
            titleBgSp:addChild(titleSp)

            local titleLb = GetTTFLabelWrap(content[3][1],content[3][2],CCSizeMake(titleSp:getContentSize().width-25,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
            titleLb:setPosition(titleSp:getContentSize().width/2,titleSp:getContentSize().height/2)
            titleSp:addChild(titleLb)

        else
            for k=1,4 do
                    if pType==4 then
                    elseif pType==5 then
                    elseif k~=1 and k~=SizeOfTable(content) then
                          local lineSprite = CCSprite:createWithSpriteFrameName("LineCross.png")
                          lineSprite:setAnchorPoint(ccp(0.5,0.5))
                          lineSprite:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height-2-(k*hSpace)))
                          backSprie:addChild(lineSprite,2)
                          lineSprite:setScaleX(0.8)
                    end
                    local v=content[k]
                    if v~=nil then
                          local message=v[1]
                          local size=v[2]
                          local color=v[3]
                          if message==nil then
                                message=""
                          end
                          if size==nil then
                                size=30
                        end
                
                      local contentLb = GetTTFLabelWrap(message,size,CCSizeMake(backSprie:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter);
                        contentLb:setAnchorPoint(ccp(0,1))
                          local height = backSprie:getContentSize().height-20-((k-1)*hSpace)
                  local contentPosX = 20
                  if G_getCurChoseLanguage()=="ar" then
                      contentPosX = 50
                  end
                        contentLb:setPosition(ccp(contentPosX,height))
                        backSprie:addChild(contentLb,2)

                    if color~=nil then
                          contentLb:setColor(color)
                      end
                  if(pType==1)then
                    contentLb:setColor(G_ColorWhite)
                  end
                  if pType==1 and k==1 then
                      --军衔图标
                      local rankSp=nil
                      local spScale=0.7
                      if rank and rank>0 then
                          local pic=playerVoApi:getRankIconName(rank)
                          if pic then
                              rankSp=CCSprite:createWithSpriteFrameName(pic)
                              if rankSp then
                                  local contentLb1 = GetTTFLabel(message,size)
                                  local lbWidth=contentLb1:getContentSize().width
                                  if contentLb1:getContentSize().width>contentLb:getContentSize().width then
                                      lbWidth=contentLb:getContentSize().width
                                  end
                                  rankSp:setScale(spScale)
                                  local rankPosX = lbWidth+rankSp:getContentSize().width/2*spScale+30
                                  local rankPosY = height-(rankSp:getContentSize().height<50 and 34 or rankSp:getContentSize().height/2)*spScale+5
                                  if G_getCurChoseLanguage()=="ar" then
                                      rankPosX = rankPosX + 35
                                      rankPosX = self.bgSize.width-rankPosX
                                  end
                                  rankSp:setPosition(rankPosX,rankPosY)
                                  -- if G_getCurChoseLanguage()=="ar" then
                                  --   rankSp:setPositionX()
                                  -- end
                                  backSprie:addChild(rankSp,2)
                              end
                          end
                      end
                      --跨服战排名前3名称号图标
                      local wrIcon=nil
                      local iconScale=0.7
                      local serverWarRank=serverWarRank or 0
                      local startTime=startTime or 0
                      if serverWarRank and serverWarRank>0 and startTime and startTime>0 and serverWarPersonalVoApi then
                          local icon,sType=serverWarPersonalVoApi:getRankIcon(serverWarRank,startTime)
                          if icon and (sType==1 or sType==2) then
                              local function showTip()
                                  if G_checkClickEnable()==false then
                                      do
                                          return
                                      end
                                  else
                                      base.setWaitTime=G_getCurDeviceMillTime()
                                  end
                                  PlayEffect(audioCfg.mouseClick)

                                  smallDialog:showServerWarRankDialog("TankInforPanel.png",CCSizeMake(550,250),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,layerNum+1,serverWarRank)
                              end
                              wrIcon=LuaCCSprite:createWithSpriteFrameName(icon,showTip)
                              if wrIcon then
                                  local contentLb1 = GetTTFLabel(message,size)
                                  local lbWidth=contentLb1:getContentSize().width
                                  if contentLb1:getContentSize().width>contentLb:getContentSize().width then
                                      lbWidth=contentLb:getContentSize().width
                                  end
                                  if rankSp then
                                      lbWidth=lbWidth+rankSp:getContentSize().width*spScale
                                  end
                                  wrIcon:setTouchPriority(-(layerNum-1)*20-4)
                                  wrIcon:setScale(iconScale)
                                  wrIcon:setPosition(ccp(20+lbWidth+wrIcon:getContentSize().width/2*iconScale+15,height-wrIcon:getContentSize().height/2*iconScale+5))
                                  backSprie:addChild(wrIcon,2)

                                  if sType==2 then
                                      local graySp=GraySprite:createWithSpriteFrameName(icon)
                                      if graySp then
                                          graySp:setPosition(getCenterPoint(wrIcon))
                                          wrIcon:addChild(graySp,1)
                                          wrIcon:setOpacity(0)
                                      end
                                  end
                              end
                          end
                      end
                  end
                  --print("show player",type,k,targetName,bagVoApi:isShowSearchBtn())
                  --侦查按钮，弹出侦查敌人基地和部队的选择按钮面板
                  if pType==1 and k==2 and targetName and bagVoApi:isShowSearchBtn()==true then
                      local function showSelectSmallDialog()
                          if G_checkClickEnable()==false then
                              do
                                  return
                              end
                          else
                              base.setWaitTime=G_getCurDeviceMillTime()
                          end
                          PlayEffect(audioCfg.mouseClick)
                          bagVoApi:showSelectSearchSmallDialog(targetName,layerNum+1)
                      end
                      local selectItem=GetButtonItem6("newUI_btn5.png",showSelectSmallDialog,getlocal("scout_btn"),G_getLS(22,18))
                      selectItem:setScale(0.75)
                      selectItem:setPosition(backSprie:getContentSize().width-70,height1)
                      selectMenu=CCMenu:createWithItem(selectItem)
                      local height1 = height-selectItem:getContentSize().height/2*0.8+10
                      selectMenu:setPosition(0,0)
                      selectMenu:setTouchPriority(-(layerNum-1)*20-4)
                      backSprie:addChild(selectMenu)
                  end
                  end
            end 
        end
    end
    
  
    if protected==true and pType==3 then
        local protectedLb = GetTTFLabel(getlocal("city_info_protected_state"),G_textSize)
        protectedLb:setAnchorPoint(ccp(1,1))
        protectedLb:setPosition(ccp(backSprie:getContentSize().width-20,backSprie:getContentSize().height-20-(3*hSpace)))
        backSprie:addChild(protectedLb,2)
        protectedLb:setColor(G_ColorRed)
    end

    if itemTab then
        for k,v in pairs(itemTab) do
            if v~=nil then
                itemTab[k]:setTouchPriority(-(layerNum-1)*20-2)
                backSprie:addChild(itemTab[k],2)
                if pType==5 then
                    if k==1 then
                        itemTab[k]:setPosition(ccp(70,25))
                    end
                elseif pType==3 or pType==2 or pType==4 then
                    itemTab[k]:setPosition(ccp(470,backSprie:getContentSize().height-38-((k-1)*hSpace)))
                end
            end
        end
    end 

    local btnNum = 0
    if leftStr and leftCallBack then
        btnNum = btnNum + 1
    end

    if rightStr and rightCallBack then
        btnNum = btnNum + 1
    end

    if str3 and callBack3 then
        btnNum = btnNum + 1
    end

    if str4 and callBack4 then
        btnNum = btnNum + 1
    end
    
    local textSize = G_getLS(22,18)
    local btnPosXTb = G_getIconSequencePosx(2, size.width / btnNum, size.width/2, btnNum)
    local btnPosY = 55

    local operateMenu = CCMenu:create()
    operateMenu:setPosition(0, 0)
    operateMenu:setTouchPriority(-(layerNum - 1) * 20 - 6)
    dialogBg:addChild(operateMenu)

    local initBtnNum = 1

    
    --左按钮
    local leftItem
    local leftMenu
    if leftStr and leftCallBack then
        local function leftHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if pType==1 then
                local success=leftCallBack()
                if success then
                    close()
                else
                    PlayEffect(audioCfg.mouseClick)
                end
            else
                if pType==5 then
                    close()
                else
                    PlayEffect(audioCfg.mouseClick)
                    if pType==2 then
                        self:realClose()
                    end
                end
                leftCallBack()
            end
        end
        

        leftItem=GetButtonItem6("newUI_btn5.png",leftHandler,leftStr,textSize)
        leftItem:setPosition(btnPosXTb[initBtnNum],btnPosY)
        operateMenu:addChild(leftItem)
        initBtnNum = initBtnNum + 1
    end
    --右按钮
    local rightItem
    local rightMenu
    if rightStr and rightCallBack then
        local function rightHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if pType==1 or pType==5 then
                local success=rightCallBack()
                if success then
                    close()
                else
                    PlayEffect(audioCfg.mouseClick)
                end
            else
                PlayEffect(audioCfg.mouseClick)
                --if protected==true and pType==3 then
                if pType==3 or pType==4 then
                    rightCallBack()
                else
                    close()
                    rightCallBack()
                end
            end
        end
        rightItem=GetButtonItem6("newUI_btn5.png",rightHandler,rightStr,textSize)
        rightItem:setPosition(btnPosXTb[initBtnNum],btnPosY)
        operateMenu:addChild(rightItem)

        initBtnNum = initBtnNum + 1
    end

    if pType==2 then
        if leftMenu then leftMenu:setPosition(ccp(size.width/2,50)) end
    end

    --目前只有聊天屏蔽按钮用，pType==1
    if str3 and callBack3 then
        local function clickHandler3()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if callBack3 then
                callBack3()
            end
        end
        local shieldItem=GetButtonItem6("newUI_btn5.png",clickHandler3,str3,textSize)
        shieldItem:setPosition(btnPosXTb[initBtnNum],btnPosY)
        operateMenu:addChild(shieldItem)

        initBtnNum = initBtnNum + 1
    end
    
    if str4 and callBack4 then

        local function clickHandler4()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if callBack4 then
                callBack4()
            end
        end
        local listItem=GetButtonItem6("newUI_btn5.png",clickHandler4,str4,textSize)
        listItem:setPosition(btnPosXTb[initBtnNum],btnPosY)
        operateMenu:addChild(listItem)
    end
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
        touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
        local rect=CCSizeMake(640,G_VisibleSizeHeight)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(180)
        touchDialogBg:setPosition(ccp(0,0))
        self.dialogLayer:addChild(touchDialogBg);

    if pType==1 then
        G_AllianceDialogTb["chatSmallDialog"]=self
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function smallDialog:initBattleResultDialog(bgSrc,size,fullRect,inRect,isVictory,callBack,isuseami,layerNum,award,resultStar,isFuben,battleType)
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    end
    if isVictory==nil then
        isVictory = false
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    dialogBg:setOpacity(0)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:userHandler()

    local function operateHandler(tag,object)
        if G_checkClickEnable()==false then
                    do
                        return
                    end
        end
        --PlayEffect(audioCfg.mouseClick)
        --   if callBack then
               --     callBack(tag,object)
            -- end

        -- if isFuben~=true then
        --     storyScene.checkPointDialog[1]=nil
        --     for k,v in pairs(base.commonDialogOpened_WeakTb) do
        --         if base.commonDialogOpened_WeakTb[k]~=nil and base.commonDialogOpened_WeakTb[k].bgLayer~=nil then
        --             base.commonDialogOpened_WeakTb[k]:setDisplay(true)
        --         end
        --         base.commonDialogOpened_WeakTb[k]:close(false)
        --     end
        --     base.commonDialogOpened_WeakTb={}
        -- end
            local dlayerNum=20--6
            if tag==1 then
                --"研发科技"
                local bid=3
                local type=8
                local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
                if buildVo and buildVo.status>0 then
                        G_goto(GT_tech, dlayerNum, 1)
                end
            elseif tag==2 then
                --“建造舰船”
                local bid=11
                local type=6
                local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
                if buildVo and buildVo.status>0 then
                        G_goto(GT_tankfactory, dlayerNum, 1)
                end
            elseif tag==3 then
                  --"提升统率"
            playerVoApi:showPlayerDialog(1,dlayerNum,true)
            elseif tag==4 then
                  --"提升技能"
            playerVoApi:showPlayerDialog(2,dlayerNum,true)
            elseif tag==5 then
                  --"修理舰船"
                  require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
            local td=tankDefenseDialog:new(dlayerNum,true,true)
            local tbArr={}--{getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("repair"),true,dlayerNum)
            -- td:tabClick(2)
                sceneGame:addChild(dialog,dlayerNum)        
            end
        if callBack then
             callBack(tag,object)
        end
        self:realClose()
    end

    local function closeHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        self.bgLayer:setVisible(false)
        local flag=checkPointVoApi:getRefreshFlag()
        if flag==0 and G_WeakTb.checkPoint then
            G_WeakTb.checkPoint:refresh()
        end
        if callBack then
            callBack(tag,object)
        end
        self:realClose()
    end

    --判断是否有需要修理的坦克
    local repairTanks=tankVoApi:getRepairTanks()
    local isShowRepair=false
    if repairTanks~=nil then
        local RepairNum=SizeOfTable(repairTanks)
        if RepairNum>0 and newGuidMgr:isNewGuiding()==false then
            isShowRepair=true
        end
    end
    -- 异星武器相关不显示修理按钮
    if battleType==8 or battleType==9 or battleType == 13 then
        isShowRepair = false
    end

    -- 分享、修理、关闭等按钮的起始y坐标 
    local btnPosY = 20
    local bgHeight=0
    local isShowShareBtn = false
    if isVictory==true and resultStar==3 and newGuidMgr:isNewGuiding()==false then
        if G_isShowShareBtn() then --只有facebook显示分享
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
            local btnTextSize = 30
            if G_getCurChoseLanguage()=="ru" then
                btnTextSize = 25
            end
            local feedBtnItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",sendFeedHandler,7,getlocal("feedBtn"),btnTextSize)
            feedBtnItem:setPosition(0,0)
            feedBtnItem:setAnchorPoint(CCPointMake(0,0))
            local feedBtn = CCMenu:createWithItem(feedBtnItem)
            feedBtn:setTouchPriority(-(layerNum-1)*20-4)
            local xPos = size.width/2-50-feedBtnItem:getContentSize().width
            if isShowRepair==true then
                xPos = size.width/2-25-feedBtnItem:getContentSize().width*3/2
            end
            feedBtn:setPosition(ccp(xPos,btnPosY))---feedBtnItem:getContentSize().width-80
            self.bgLayer:addChild(feedBtn,2)
            -- self.closeBtn:setPosition(ccp(80,20))
            local textS_ize
            if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
                textS_ize=18
            else
                textS_ize=25
            end
            local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),textS_ize,CCSizeMake(25*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            feedDescLable:setAnchorPoint(ccp(0.5,0))
            feedDescLable:setPosition(ccp(self.bgLayer:getContentSize().width/2,btnPosY+feedBtnItem:getContentSize().height+5))--feedBtnItem:getContentSize().height+
            self.bgLayer:addChild(feedDescLable,1)
            bgHeight=bgHeight+20
            isShowShareBtn = true
        end
    end

      -- 胜利或者有奖励 显示修理按钮
    if isVictory==true or (award and SizeOfTable(award)>0) then
        if isShowRepair==true then
            local repairBtnName = "BtnRechargeSmall.png"
            local repairBtnNameDown = "BtnRechargeSmall_Down.png"
            -- 副本战败更换蓝色按钮
            if isFuben==true and isVictory==false then
                repairBtnName = "BtnOkSmall.png"
                repairBtnNameDown = "BtnOkSmall_Down.png"
            end
            local repairItem = GetButtonItem(repairBtnName,repairBtnNameDown,repairBtnNameDown,operateHandler,5,getlocal("fight_fail_tip_15"),28)
            local repairItemMenu = CCMenu:createWithItem(repairItem)
            repairItemMenu:setTouchPriority(-(layerNum-1)*20-4)
            self.bgLayer:addChild(repairItemMenu,2)
            repairItem:setAnchorPoint(ccp(0,0))
            if isShowShareBtn==true then
                repairItemMenu:setPosition(ccp(size.width/2-repairItem:getContentSize().width/2,btnPosY))
            else
                repairItemMenu:setPosition(ccp(size.width/2-50-repairItem:getContentSize().width,btnPosY))
            end
        end
    end
    
    local closeBtnName = "BtnRechargeSmall.png"
    local closeBtnDownName = "BtnRechargeSmall_Down.png"
    if isVictory==false then
        closeBtnName = "BtnOkSmall.png"
        closeBtnDownName = "BtnOkSmall_Down.png"
    end
    local closeBtnItem = GetButtonItem(closeBtnName,closeBtnDownName,closeBtnDownName,closeHandler,6,getlocal("fight_close"),30)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setPosition(0,0)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.bgLayer:addChild(self.closeBtn,2)
    -- 关闭按钮的位置
    local closePosX = size.width/2+50
    local closePosY = btnPosY
    -- 胜利的结算面板
    if isVictory==true then
        -- 显示分享按钮 
        if isShowShareBtn==true then
            -- 显示修理按钮
            if isShowRepair==true then
                closePosX = size.width/2+25+closeBtnItem:getContentSize().width/2
                closePosY = btnPosY
            end
        else
            -- 不显示修理按钮
            if isShowRepair==false then
                closePosX = size.width/2-closeBtnItem:getContentSize().width/2
            else
                closePosX = size.width/2+50
            end
        end
    -- 显示失败面板
    else
        -- 失败面板的修理按钮在上面，所有关闭居中
        closePosX = size.width/2-closeBtnItem:getContentSize().width/2
        -- 军团副本的修理按钮在下面，关闭靠右
        if isFuben==true and isShowRepair==true then
            closePosX = size.width/2 + 20
        end
    end
    -- 分享、修改、关闭等按钮需要的高度
    bgHeight = bgHeight + 50

    self.closeBtn:setPosition(ccp(closePosX,closePosY))
    
    -- 战斗胜负的标志精灵
    local battleFlagSp = nil
    local isVictoryLabel
    if isVictory==true or (award and SizeOfTable(award)>0) then
            height=120
            -- bgHeight=bgHeight+height
        local function setExpAndHonorsIcon(v,parent,iconSize,bgWidth,bgHeight)
            -- 奖励图标
            local icon
            if v.key=="exp" then
                icon = CCSprite:createWithSpriteFrameName("exp_result_image.png")
                if battleType==9 then
                    icon = CCSprite:createWithSpriteFrameName("alienWeapon_expIcon.png")
                end
            else
                icon = CCSprite:createWithSpriteFrameName("honors_result_image.png")
            end
            local scale = 1
            if icon then
                parent:addChild(icon,1)
                scale=iconSize/icon:getContentSize().width
                icon:setScale(scale)
            end
            -- 奖励名称
            local nameLable = GetTTFLabelWrap(v.name,25,CCSize(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            parent:addChild(nameLable,1)
            -- 奖励数量
            local numLable = GetTTFLabel("x"..v.num,25)
            parent:addChild(numLable,1)
            -- 经验靠左，声望靠右
            if v.key=="exp" then
                nameLable:setAnchorPoint(ccp(1,0.5))
                icon:setAnchorPoint(ccp(1,0.5))
                numLable:setAnchorPoint(ccp(0,0.5))
                nameLable:setPosition(ccp(bgWidth-10,bgHeight+10))
                icon:setPosition(ccp(nameLable:getPositionX()-nameLable:getContentSize().width-5,bgHeight))
                numLable:setPosition(ccp(icon:getPositionX()+5,bgHeight-nameLable:getContentSize().height+10))
            else
                numLable:setAnchorPoint(ccp(0,0.5))
                nameLable:setAnchorPoint(ccp(0,0.5))
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(bgWidth+68,bgHeight))
                nameLable:setPosition(ccp(icon:getPositionX()+iconSize+5,bgHeight+10))
                numLable:setPosition(ccp(icon:getPositionX()+iconSize+5,bgHeight-nameLable:getContentSize().height+10))
            end
            if parent:getChildByTag(10119)==nil then
                local lineSp
                if isVictory==true then
                    lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
                else
                    lineSp = GraySprite:createWithSpriteFrameName("battle_result_line.png")
                end
                lineSp:setAnchorPoint(ccp(0.5,1))
                lineSp:setTag(10119)
                lineSp:setScaleX(0.75)
                lineSp:setPosition(ccp(bgWidth,icon:getPositionY()-icon:getContentSize().height*scale/2-5))
                parent:addChild(lineSp,1)
            end
        end
            if award then
            local awardNum=SizeOfTable(award)
            local expOrHonorFlag = false
            for k,v in pairs(award) do
                if (v.key=="exp" and v.type~="am") or v.key=="honors" then
                    awardNum = awardNum - 1
                    expOrHonorFlag = true
                end
            end
            if awardNum==0 then
                bgHeight=bgHeight+height
            end
                local awardHeight=(math.ceil(awardNum/2)+1)*120+20
            local aCount = 0
            local bgHeightOff = expOrHonorFlag==false and 50 or 0
                for k,v in pairs(award) do
                print("award",k,v.name,v.num)
                if (v.key=="exp" and v.type~="am") or v.key=="honors" then
                    setExpAndHonorsIcon(v,self.bgLayer,60,self.bgLayer:getContentSize().width/2,(bgHeight+awardHeight))
                else
                    if v and v.name and v.num then
                        aCount = aCount + 1
                        local awidth = 70+((aCount-1)%2)*270
                        local aheight = awardHeight-(math.floor((aCount+1)/2))*120+80
                        local iconSize=100
                        local icon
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
                        elseif v.type and (v.type=="p" or v.type=="f" or v.type=="m" or v.type=="n" or v.type=="am") then
                                icon = G_getItemIcon(v,iconSize) 
                        elseif v.pic and v.pic~="" then
                            if v.type and v.type == "egg" then--这里需要彩蛋的图片
                              if G_isArab() == true then
                                  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
                              else
                                  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
                              end
                            elseif v.type and v.type == "zongzizuozhan" then
                              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acDragonBFImages.plist")
                            end
                            icon = CCSprite:createWithSpriteFrameName(v.pic)
                        end
                        if icon then
                            icon:setAnchorPoint(ccp(0,0))
                            icon:setPosition(ccp(awidth,aheight+bgHeight-height))
                            self.bgLayer:addChild(icon,1)
                            local scale=iconSize/icon:getContentSize().width
                            local scale2 = iconSize/icon:getContentSize().height
                            if scale > scale2 then
                               scale = scale2
                            end
                            icon:setScale(scale)

                            -- 判断图标是否需要背景
                            if v.iconbg and v.iconbg~="" then
                                local iconBg = CCSprite:createWithSpriteFrameName(v.iconbg)
                                local bgsize = 100
                                iconBg:setScale((bgsize/iconBg:getContentSize().width)/scale)
                                iconBg:setPosition(getCenterPoint(icon))
                                icon:addChild(iconBg,-1)
                            end
                        end
                        local nls = 25
                        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
                            nls = 16
                        end
                        local nameLable = GetTTFLabelWrap(v.name,nls,CCSize(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        nameLable:setAnchorPoint(ccp(0,1))
                        nameLable:setPosition(ccp(awidth+iconSize+5,aheight+100+bgHeight-height-5))
                        self.bgLayer:addChild(nameLable,1)
                        local numLable = GetTTFLabel("x"..v.num,25)
                        numLable:setAnchorPoint(ccp(0,0))
                        numLable:setPosition(ccp(awidth+iconSize+5,aheight+5+bgHeight-height))
                        self.bgLayer:addChild(numLable,1)
                        -- 海兵经验需要特殊处理
                        if v.type=="am" and v.key=="exp" then
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                        end
                    end
                end
                end
                bgHeight=bgHeight+awardHeight-bgHeightOff
            else
                bgHeight=bgHeight+40+20+120
            end
            bgHeight=bgHeight+60
        if award then
                isVictoryLabel=GetTTFLabel(getlocal("fight_award"),30)
            else
                isVictoryLabel=GetTTFLabel(getlocal("fight_award")..getlocal("fight_content_null"),30)
            end
        -- 如果是副本失败了，则显示失败
        if isVictory==false then
            isVictoryLabel:setString(getlocal("fight_content_result_defeat"))
        else
            isVictoryLabel:setColor(G_ColorYellowPro)
        end
        isVictoryLabel:setAnchorPoint(ccp(0.5,0.5))
        isVictoryLabel:setPosition(ccp(size.width/2,bgHeight+25))
        self.bgLayer:addChild(isVictoryLabel,1)
        if isVictory==true then
                local victorySpBg = CCSprite:createWithSpriteFrameName("battle_result_sign_victory.png")
            victorySpBg:setAnchorPoint(ccp(0.5,0))
            victorySpBg:setOpacity(255)
            victorySpBg:setPosition(ccp(size.width/2+5,bgHeight+120))
              self.bgLayer:addChild(victorySpBg,2)
            if PlatformManage~=nil then
                if platCfg.platCfgShowWinOrLose[G_curPlatName()]~=nil then
                    local victorySp = CCSprite:createWithSpriteFrameName("SuccessShape.png")
                    victorySp:setAnchorPoint(ccp(0.5,1))
                    local spPos=getCenterPoint(victorySpBg)
                    victorySp:setPosition(spPos.x,spPos.y-10)
                    victorySpBg:addChild(victorySp,2)
                end
            end
            --星星动画
            -- if resultStar and resultStar>0 then
            --     battleScene:showStarAni(victorySpBg,resultStar)
            -- end
            battleFlagSp = victorySpBg
        else
            local loseSpBg = CCSprite:createWithSpriteFrameName("battle_result_sign_lose.png")
            loseSpBg:setPosition(ccp(size.width/2,bgHeight+150))
            loseSpBg:setOpacity(255)
            self.bgLayer:addChild(loseSpBg,2)
            if PlatformManage~=nil then
                if  platCfg.platCfgShowWinOrLose[G_curPlatName()]~=nil  then
                    local loseSp = CCSprite:createWithSpriteFrameName("LoseShape.png")
                    loseSp:setAnchorPoint(ccp(0.5,1))
                    local spPos=getCenterPoint(loseSpBg)
                    loseSp:setPosition(spPos.x,spPos.y-10)
                    loseSpBg:addChild(loseSp,2)
                end
            end
            --星星动画
            -- if resultStar and resultStar>0 then
            --     battleScene:showStarAni(loseSpBg,resultStar)
            -- end
            battleFlagSp = loseSpBg
        end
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
            local againItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",againHandler,nil,getlocal("alienWeapon_rob_again"),30)
            againItem:setAnchorPoint(ccp(0,0))
            local againMenu = CCMenu:createWithItem(againItem)
            againMenu:setTouchPriority(-(layerNum-1)*20-4)
            againMenu:setPosition(ccp(size.width/2-25-againItem:getContentSize().width,self.closeBtn:getPositionY()))
            self.bgLayer:addChild(againMenu,2)

            self.closeBtn:setPosition(ccp(size.width/2+25,self.closeBtn:getPositionY()))
        end
    else
            bgHeight=bgHeight+350+200
            local height
            local showTab={"1","2","3","4","5"}
            local hSpace=80
            --判断是否显示修理按钮
            if isShowRepair==false then
                  table.remove(showTab,5)
            end
            --判断是否建造科技中心
            local techCenterVo=buildingVoApi:getBuildiingVoByBId(3)
            local isShowTech=true
            if techCenterVo.status==-1 or techCenterVo.status==0 then
                  isShowTech=false
            end
            if isShowTech==false then
                  table.remove(showTab,1)
            end
            --判断是否建造坦克营
            local tankTuningVo=buildingVoApi:getBuildiingVoByBId(11)
            if tankTuningVo.status==-1 or tankTuningVo.status==0 then
                  if isShowTech==false then
                      table.remove(showTab,1)
                  else
                      table.remove(showTab,2)
                  end
            end
        

            hSpace=hSpace+(5-SizeOfTable(showTab))*20
            local tabNum=SizeOfTable(showTab)
            for k,v in pairs(showTab) do
                height=bgHeight-20-hSpace*k
                local operateLb=GetTTFLabelWrap(getlocal("fight_fail_tip_"..tostring(v)),25,CCSize(size.width-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                operateLb:setAnchorPoint(ccp(0,0.5))
                operateLb:setPosition(ccp(30,height+20))
                self.bgLayer:addChild(operateLb,2)
                operateLb:setColor(G_ColorYellow)
                local operateItem
            local btnTextSize = 30
            if G_getCurChoseLanguage()=="pt" then
                btnTextSize = 25
            elseif G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
                btnTextSize = 20
            end
            if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
                btnTextSize=20
            end
                if tonumber(v)==3 then
                      operateItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",operateHandler,tonumber(v),getlocal("fight_fail_tip_1"..tostring(v)),btnTextSize)
                else
                      operateItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",operateHandler,tonumber(v),getlocal("fight_fail_tip_1"..tostring(v)),btnTextSize)
                end
                operateItem:setAnchorPoint(ccp(0,0.5))
                local operateItemMenu = CCMenu:createWithItem(operateItem)
                operateItemMenu:setTouchPriority(-(layerNum-1)*20-4)
                operateItemMenu:setPosition(ccp(size.width-operateItem:getContentSize().width-20,height+15))
                self.bgLayer:addChild(operateItemMenu,2)
            end
            bgHeight=bgHeight+50
            isVictoryLabel=GetTTFLabel(getlocal("battle_lose_content"),25)
        isVictoryLabel:setAnchorPoint(ccp(0,1))
        isVictoryLabel:setPosition(ccp(20,bgHeight-50))
        self.bgLayer:addChild(isVictoryLabel,1)
            local loseSpBg = CCSprite:createWithSpriteFrameName("battle_result_sign_lose.png")
        loseSpBg:setPosition(ccp(size.width/2+3.5,bgHeight+142))
        loseSpBg:setOpacity(255)
            self.bgLayer:addChild(loseSpBg,2)
            if PlatformManage~=nil then
            if platCfg.platCfgShowWinOrLose[G_curPlatName()]~=nil then
                local loseSp = CCSprite:createWithSpriteFrameName("LoseShape.png")
                loseSp:setAnchorPoint(ccp(0.5,1))
                local spPos=getCenterPoint(loseSpBg)
                loseSp:setPosition(spPos.x,spPos.y-10)
                loseSpBg:addChild(loseSp,2)
            end
        end
        -- 很遗憾
        local isLoseLabel=GetTTFLabel(getlocal("fight_content_result_defeat"),30)
        isLoseLabel:setAnchorPoint(ccp(0.5,0.5))
        isLoseLabel:setPosition(ccp(size.width/2,bgHeight+25))
        self.bgLayer:addChild(isLoseLabel,1)

        battleFlagSp = loseSpBg
    end
    bgHeight=bgHeight+50
    --[[
    titleLb=GetTTFLabel(titleStr,30)
      titleLb:setAnchorPoint(ccp(0.5,1))
      titleLb:setPosition(ccp(size.width/2,bgHeight-25))
      self.bgLayer:addChild(titleLb,1)
    ]]
    local bgSize=CCSizeMake(size.width,bgHeight)
    --self.bgSize=bgSize
    self.bgLayer:setContentSize(bgSize)
    if self.isUseAmi then
        self:show()
    end
    -- local dialogBgUp
    -- if isVictory==true then
    --     dialogBgUp = CCSprite:createWithSpriteFrameName("battle_result_bg_up.png")
    -- else
    --     dialogBgUp = GraySprite:createWithSpriteFrameName("battle_result_bg_up.png")
    -- end
    -- dialogBgUp:setAnchorPoint(ccp(0.5,0))
    -- dialogBgUp:setPosition(ccp(bgSize.width/2,bgSize.height-15))
    -- dialogBg:addChild(dialogBgUp)

    if isVictory==true then
        local bgUpLightSp = CCSprite:createWithSpriteFrameName("battle_result_bg_light.png")
        bgUpLightSp:setAnchorPoint(ccp(0.5,0.5))
        bgUpLightSp:setPosition(ccp(bgSize.width/2,bgSize.height-30+170))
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
        -- local function showFlagBgParticle()
        --     local lightParticle = CCParticleSystemQuad:create("public/btnParticle/battleResultBgParticle.plist")
        --     lightParticle.positionType=kCCPositionTypeFree
        --     lightParticle:setPosition(ccp(battleFlagSp:getContentSize().width/2,battleFlagSp:getContentSize().height/2))
        --     battleFlagSp:addChild(lightParticle,-1)
        -- end
        local flagScale = CCScaleTo:create(0.2,1)
        local flagFadeIn = CCFadeIn:create(0.1)
        local flagArr = CCArray:create()
        flagArr:addObject(flagFadeIn)
        flagArr:addObject(flagScale)
        local musicCallBack = CCCallFunc:create(playFlagMusicFunc)
        local flagSpwan = CCSpawn:create(flagArr)
        -- local showBgParticle = CCCallFunc:create(showFlagBgParticle)
        local delayTime = CCDelayTime:create(0.1)
        local showStarCallBack = CCCallFunc:create(showStarAniFunc)
        local acArr = CCArray:create()
        acArr:addObject(musicCallBack)
        -- acArr:addObject(flagSpwan)
        -- acArr:addObject(showBgParticle)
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

    local function touchLuaSpr()
    end

    -- 颜色遮罩
    local colorLayer = LuaCCScale9Sprite:createWithSpriteFrameName("battle_result_color.png",CCRect(25,25,1,1),touchLuaSpr)
    colorLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    colorLayer:setAnchorPoint(ccp(0,0))
    colorLayer:setPosition(ccp(0,0))
    waitLayer:addChild(colorLayer,1)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    -- self.bgLayer:addChild(touchDialogBg,1);
    self.bgLayer:setPosition(ccp(self.bgLayer:getPositionX(),self.bgLayer:getPositionY()-65))
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function smallDialog:initEnemyComingDialog(bgSrc,size,fullRect,inRect,istouch,isuseami,title,layerNum,itemTab)
    --[[
    if itemTab==nil or itemTab=={} then
        do return end
    end
    ]]
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function tmpFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,tmpFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    self:show()

    local titleLb=GetTTFLabel(title,40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)

    base:addNeedRefresh(self)
    self.refreshData.countdownTab={}
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local enemyAll=enemyVoApi:getEnemyAll()
            local num=SizeOfTable(enemyAll)
            return num
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth=self.bgLayer:getContentSize().width-40
            local cellHeight=130
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local cellWidth=self.bgLayer:getContentSize().width-40
            local cellHeight=130
            local enemyAll=enemyVoApi:getEnemyAll()
            local enemyVo=enemyAll[idx+1]
            if enemyVo==nil then
                do return cell end
            end

            local function touch()
            end
            local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemRedBg.png",CCRect(20, 20, 10, 10),touch)
            bgSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
            bgSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            bgSprie:setIsSallow(false)
            bgSprie:setTouchPriority(-(layerNum-1)*20-2)
            cell:addChild(bgSprie,1)
        
            local icon=CCSprite:createWithSpriteFrameName("Icon_warn.png")
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(10,cellHeight/2-5))
            icon:setScaleX(0.75)
            icon:setScaleY(0.75)
            bgSprie:addChild(icon,2)
        
            local height=bgSprie:getContentSize().height-10
            local width=icon:getContentSize().width-10

            local nameStr=enemyVo.attackerName
            local nameLabel
            if enemyVo.islandType==6 then
                nameLabel=GetTTFLabel(getlocal("enemyComingPlayer",{nameStr}),G_getLS(28,20))
            else
                nameLabel=GetTTFLabel(getlocal("enemyComingIslands",{nameStr}),G_getLS(28,20))
            end
            nameLabel:setAnchorPoint(ccp(0,1))
            nameLabel:setPosition(ccp(width,height))
            bgSprie:addChild(nameLabel,2)
        
            local locationLabel=GetTTFLabel(getlocal("city_info_coordinate")..":"..getlocal("city_info_coordinate_style",{enemyVo.place[1],enemyVo.place[2]}),25)
            locationLabel:setAnchorPoint(ccp(0,0.5))
            --locationLabel:setPosition(ccp(cellWidth-150,height))
            locationLabel:setPosition(ccp(width,height/2+5))
            bgSprie:addChild(locationLabel,2)
        
            local time=enemyVo.time-base.serverTime
            if time<0 then
                time=0
            end
            local timeStr=GetTimeStr(time)
            local countdownLabel=GetTTFLabel(getlocal("attackedTime",{timeStr}),25)
            countdownLabel:setAnchorPoint(ccp(0,0))
            countdownLabel:setPosition(ccp(width,10))
            bgSprie:addChild(countdownLabel,2)
            --self.refreshData.countdownTab[idx+1]={time=time,label=countdownLabel}
            self.refreshData.countdownTab[idx+1]={label=countdownLabel}
        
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
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-170),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.refreshData.tableView:setPosition(ccp(20,50))
    self.bgLayer:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)
    --[[
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.bgLayer:getContentSize().height-170),nil)
    tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
    tableView:setPosition(ccp(50,50))
    self.bgLayer:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(120)
    ]]
    
    local function touchDialog()
        if self.isTouch~=nil and isMoved==false then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-2)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg);
    
    self.dialogLayer:addChild(self.bgLayer,1);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function smallDialog:initUpgradeFeedDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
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
    
    local bvo=buildingVoApi:getBuildiingVoByBId(1)
    local bcfg=buildingCfg[bvo.type]
    
    local buildIcon = CCSprite:createWithSpriteFrameName("Icon_zhu_ji_di.png")
    buildIcon:setAnchorPoint(ccp(0.5,0.5))
    buildIcon:setPosition(ccp(buildIcon:getContentSize().width/2+40,self.bgSize.height-buildIcon:getContentSize().height/2-40))
    self.bgLayer:addChild(buildIcon,1)
    
    local titleStr=getlocal("congratulation")..getlocal("promptBuildFinish",{getlocal(bcfg.buildName),bvo.level})
    local txtSize = 28
    local titleLable = GetTTFLabelWrap(titleStr,txtSize,CCSize(8*txtSize,4*txtSize),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLable:setAnchorPoint(ccp(0.5,0.5))
    titleLable:setPosition(ccp(self.bgSize.width/2+25,self.bgSize.height-90))
    self.bgLayer:addChild(titleLable,1)
    
    --local lineSp = CCSprite:createWithSpriteFrameName("LineEntity.png")
    local lineSp = CCSprite:createWithSpriteFrameName("LineCross.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height/2+30))
    self.bgLayer:addChild(lineSp,1)
    lineSp:setScale(0.8)
        
    local descStr=buildingVoApi:unlockBuildingDesc()
    local txtSize = 24
    local descLable = GetTTFLabelWrap(descStr,txtSize,CCSize(20*txtSize,5*txtSize),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLable:setAnchorPoint(ccp(0.5,0.5))
    descLable:setPosition(ccp(self.bgSize.width/2,self.bgSize.height/2-50))
    self.bgLayer:addChild(descLable,1)
    descLable:setColor(G_ColorYellowPro)
    
    --分享
    local function sendFeedHandler()
        PlayEffect(audioCfg.mouseClick)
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
        G_sendFeed(3,sendFeedCallback)
    end
    local btnTextSize = 30
    if G_getCurChoseLanguage()=="ru" then
        btnTextSize = 25
    end
    local feedBtnItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sendFeedHandler,10,getlocal("feedBtn"),btnTextSize)
    feedBtnItem:setPosition(ccp(0,0))
    feedBtnItem:setAnchorPoint(CCPointMake(0.5,0))
    local feedBtn = CCMenu:createWithItem(feedBtnItem)
    feedBtn:setTouchPriority(-(layerNum-1)*20-4)
    feedBtn:setPosition(ccp(self.bgSize.width/2,20))
    self.bgLayer:addChild(feedBtn,2)
    
    local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),22,CCSizeMake(22*20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    feedDescLable:setAnchorPoint(ccp(0.5,0))
    feedDescLable:setPosition(ccp(self.bgSize.width/2,20+feedBtnItem:getContentSize().height+10))
    self.bgLayer:addChild(feedDescLable,1)
    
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
    --self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function smallDialog:tick(isArrive)
    if(self.type=="powerchangeeffect")then
    elseif(self.type=="activateDefendersDialog")then
      if serverWarTeamVoApi:getDonateFlag()==0 then
        if self.refreshData then
          if self.refreshData.tableView then
            self.refreshData.tableView:reloadData()
          end
          local cfg=serverWarTeamVoApi:getBaseDonateTimeCfg()
          if serverWarTeamVoApi:getBaseDonateNum()>=cfg[SizeOfTable(cfg)] then
            if self.refreshData.gemsDonateItem then
              self.refreshData.gemsDonateItem:setEnabled(false)
            end
            if self.refreshData.resDonateItem then
              self.refreshData.resDonateItem:setEnabled(false)
            end
          end

        end
        serverWarTeamVoApi:setDonateFlag(1)
      end
      if self.refreshData and self.refreshData.descLb then
        local baseDonateNum=serverWarTeamVoApi:getBaseDonateNum()
        local baseNum=0
        for k,v in pairs(serverWarTeamCfg.baseDonateTime) do
            if baseDonateNum>=v then
                baseNum=baseNum+serverWarTeamCfg.baseDonateNum[k]
            end
        end
        self.refreshData.descLb:setString(getlocal("serverwarteam_has_base_defenders",{baseNum}))
      end
    elseif self.type=="sendFlowerInfoDialog" or self.type=="teamSendFlowerInfoDialog" or self.type=="worldWarFlowerInfoDialog" then
      if self.refreshData then
        if self.refreshData.sendFlowerMenu then
          if serverWarPersonalVoApi:checkStatus()>30 then
            local sendFlowerMenu = tolua.cast(self.refreshData.sendFlowerMenu,"CCMenu")
            sendFlowerMenu:setPosition(ccp(10000,0))
          end
        end
        if self.refreshData.tableView then
          if self.refreshData.timeTb and self.refreshData.label then
            for k,v in pairs(self.refreshData.timeTb) do
              local endTime=v
              local cdTime=0
              if endTime then
                if endTime==base.serverTime then
                  self.refreshData.timeTb=nil
                  self.refreshData.label=nil
                  self.refreshData.timeTb={}
                  self.refreshData.label={}
                  local recordPoint = self.refreshData.tableView:getRecordPoint()
                  self.refreshData.tableView:reloadData()
                  self.refreshData.tableView:recoverToRecordPoint(recordPoint)
                else
                  cdTime=endTime-base.serverTime
                  if cdTime and cdTime>0 then
                    local label=tolua.cast(self.refreshData.label[k],"CCLabelTTF")
                    if label then
                      label:setString(getlocal("serverwar_result")..GetTimeStr(cdTime))
                    end
                  end
                end
              end
            end
          end
        end
      end
    elseif self.type=="alienWeaponTradeTask" then
        if self.refreshData and self.refreshData.leftTimeLb and self.refreshData.leftTimeLb.setString then
            if self.refreshData.tradeInfo then
                local state = alienWeaponTradeVoApi:getTradeState(self.refreshData.tradeInfo)
                local showTime
                if state==0 then
                    showTime = alienWeaponTradeVoApi:getTime()
                elseif state==1 then
                    showTime = self.refreshData.tradeInfo.et-base.serverTime
                end
                if showTime then
                    self.refreshData.leftTimeLb:setString(GetTimeStrForFleetSlot(showTime))
                end
            end
        end
    else
        local flag=enemyVoApi:getFlag()
        if flag==0 then
            local hasEnemy=enemyVoApi:hasEnemy()
            if hasEnemy==true then
                if self.refreshData.tableView~=nil then
                    if self.refreshData.countdownTab~=nil then
                        for k,v in pairs(self.refreshData.countdownTab) do
                            self.refreshData.countdownTab[k]=nil
                        end
                    end
                    self.refreshData.countdownTab={}
                    self.refreshData.tableView:reloadData()
                end
            else
                self:close()
            end
            enemyVoApi:setFlag(1)
        else
            if self.refreshData.countdownTab~=nil then
                local enemyAll=enemyVoApi:getEnemyAll()
                for k,v in pairs(enemyAll) do
                    if v and v.time and self.refreshData.countdownTab[k] then
                        local time=v.time-base.serverTime
                        if time<0 then
                            time=0
                        end
                        if self.refreshData.countdownTab[k].label then
                            self.refreshData.countdownTab[k].label:setString(getlocal("attackedTime",{GetTimeStr(time)}))
                        end
                    end
                end
            end
        end
    end
end

function smallDialog:fastTick()
    if(self.type=="usePropsDialog") or (self.type=="buyPropsDialog") or (self.type=="makePropsDialog") or (self.type=="buyThingsDialog") then
        self.fastTickIndex=self.fastTickIndex+1
        -- print("self.fastTickIndex",self.fastTickIndex)
        local isChange=false
        local firstIndex=12
        local interval=3
        if self.fastTickIndex==1 then
            isChange=true
        elseif self.fastTickIndex<=firstIndex then
            if self.fastTickIndex==firstIndex then
                isChange=true
            end
        elseif self.fastTickIndex>firstIndex and self.fastTickIndex<=(firstIndex+interval*3) then
            if self.fastTickIndex%interval==0 then
                isChange=true
            end
        else
            isChange=true
        end
        if isChange==true then
            if self.isAdd==true then
                self.useNum=self.useNum+1
                if self.useNum>=self.maxNum then
                    self.useNum=self.maxNum
                    -- self.increaseBtn:setEnabled(false)
                    self.increaseSp1:setVisible(false)
                    self.increaseSp2:setVisible(true)
                    base:removeFromNeedRefresh(self)
                end
                -- self.reduceBtn:setEnabled(true)
                self.reduceSp1:setVisible(true)
                self.reduceSp2:setVisible(false)
            else
                self.useNum=self.useNum-1
                if self.useNum<=1 then
                    self.useNum=1
                    -- self.reduceBtn:setEnabled(false)
                    self.reduceSp1:setVisible(false)
                    self.reduceSp2:setVisible(true)
                    base:removeFromNeedRefresh(self)
                end
                -- self.increaseBtn:setEnabled(true)
                self.increaseSp1:setVisible(true)
                self.increaseSp2:setVisible(false)
            end
            if self.addLb then
              self.addLb:setString(getlocal(self.tipStr,{self.useNum*self.oneCost}))
            end
            self.numLb:setString(getlocal("scheduleChapter",{self.useNum,self.maxNum}))
            if self.type=="buyPropsDialog" and self.itemCost and self.itemCostLb then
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
            end
        end
    elseif(self.type=="powerchangeeffect")then
        if(self.fastTickIndex<=0)then
            local allTickEnd=true
            if(self.powerChangeRollTogether)then
                self.fastTickIndex=3
            else
                self.fastTickIndex=1
            end
            if(self.powerChangeFlag==0)then
            else
                for i=1,self.powerChangeStrlen do
                    --如果这一位的标志为0,说明还没转满一圈,继续转
                    if(self.powerChangeFlagTb[i]==0)then
                        allTickEnd=false
                        if(self.powerChangeTmpTb[i]~=nil)then
                            self.powerChangeTmpTb[i]=self.powerChangeTmpTb[i]+1
                            if(self.powerChangeTmpTb[i]>=10)then
                                self.powerChangeTmpTb[i]=0
                            end
                            if(self.powerChangeStartTb[i]~=nil and self.powerChangeTmpTb[i]==self.powerChangeStartTb[i])then
                                self.powerChangeFlagTb[i]=1
                            elseif(self.powerChangeStartTb[i]==nil and self.powerChangeTmpTb[i]==0)then
                                self.powerChangeFlagTb[i]=1
                            end
                        --如果临时tb的这一位为nil, 说明两个数的位数不一样, 需要做进位处理, 如果该位的上一位为0, 说明已经转过10了, 就进位
                        elseif(self.powerChangeFlagTb[i-1]==1)then
                            self.powerChangeTmpTb[i]=1
                        end
                        if(self.powerChangeRollTogether~=true)then
                            break
                        end
                    --如果这一位的标志为1,说明已经转够一圈, 那么转到指定数之后就该停了
                    else
                        if(self.powerChangeTmpTb[i]~=self.powerChangeEndTb[i])then
                            allTickEnd=false
                            if(self.powerChangeTmpTb[i]~=nil)then
                                self.powerChangeTmpTb[i]=self.powerChangeTmpTb[i]+1
                                if(self.powerChangeTmpTb[i]>=10)then
                                    self.powerChangeTmpTb[i]=0
                                end
                            elseif(self.powerChangeFlagTb[i-1]==1)then
                                self.powerChangeTmpTb[i]=1
                            end
                            if(self.powerChangeRollTogether~=true)then
                                break
                            end
                        end
                    end
                end
            end
            local str=table.concat(self.powerChangeTmpTb)
            if(self.powerChangeLb and self.powerChangeLb.setString)then
                self.powerChangeLb:setString(string.reverse(str))
            end
            if(allTickEnd)then
                self.powerChangeStartTb=nil
                self.powerChangeEndTb=nil
                self.powerChangeTmpTb=nil
                self.powerChangeFlagTb=nil
                self.powerChangeRollTogether=nil
                base:removeFromNeedRefresh(self)
                local diff=self.powerChangeEnd-self.powerChangeStart
                if(diff>0)then
                    diff="+"..diff
                end
                local changeLb=GetBMLabel(diff,G_GoldFontSrc,30)
                changeLb:setAnchorPoint(ccp(1,0.2))
                local posX=self.powerChangeLb:getPositionX()
                changeLb:setPosition(ccp(posX+self.powerChangeLb:getContentSize().width*self.powerChangeLb:getScale(),self.powerChangeLb:getPositionY()+50))
                changeLb:setScale(0.1)
                self.bgLayer:addChild(changeLb)
                local function onScaleShow()
                    self.powerChangeLb=nil
                    self.powerChangeStart=nil
                    self.powerChangeEnd=nil
                    self:close()
                end
                local callFunc=CCCallFunc:create(onScaleShow)
                local scaleTo1=CCScaleTo:create(0.3, 0.9)
                local scaleTo2=CCScaleTo:create(0.2, 0.8)
                local delay=CCDelayTime:create(0.5)
                local acArr=CCArray:create()
                acArr:addObject(scaleTo1)
                acArr:addObject(scaleTo2)
                acArr:addObject(delay)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                changeLb:runAction(seq)
            end
        else
            self.fastTickIndex=self.fastTickIndex-1
        end
    end
end


function smallDialog:initCodeRewardDialog(bgSrc,size,fullRect,inRect,isuseami,layerNum,callBackHandler)
    self.isTouch=false
    self.isUseAmi=isuseami
    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    if base.publicNumber == 1 then
      size = CCSizeMake(size.width, size.height + 200)
    end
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

    local bgSp =CCSprite:createWithSpriteFrameName("newUI_bkg10.png")
    bgSp:setAnchorPoint(ccp(0.5, 1))
    bgSp:setPosition(self.bgSize.width/2, self.bgSize.height-55)
    self.bgLayer:addChild(bgSp)
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(0,0)
    self.bgLayer:addChild(self.closeBtn,2)
    

    local titleLb=GetTTFLabel(getlocal("input_code_gift"),G_getLS(22,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)
    
    local inputLable = GetTTFLabelWrap(getlocal("input_code"),G_t4,CCSizeMake(self.bgSize.width-70,0),kCCTextAlignmentLeft,kCCTextAlignmentCenter)
    inputLable:setAnchorPoint(ccp(0,0.5))
    inputLable:setPosition(ccp(50,self.bgSize.height-120))
    inputLable:setColor(G_ColorWhite)
    self.bgLayer:addChild(inputLable,1)
    
    local function callBackTargetHandler(fn,eB,str)
    end
    local function tthandler()
    end
    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(10,10,5,5),tthandler)
    editTargetBox:setContentSize(CCSizeMake(self.bgSize.width-100,50))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(layerNum-1)*20-4)
    editTargetBox:setPosition(ccp(50+editTargetBox:getContentSize().width/2,self.bgSize.height-200))
    local targetBoxLabel=GetTTFLabel("",25)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,editTargetBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=20
    customEditBox:init(editTargetBox,targetBoxLabel,"newUI_bkg14.png",nil,-(layerNum-1)*20-4,length,callBackTargetHandler,nil,nil)
    self.bgLayer:addChild(editTargetBox,2)
    
    local function rewardHandler()
        PlayEffect(audioCfg.mouseClick)
        local targetStr=targetBoxLabel:getString()
        if targetStr==nil or targetStr=="" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("nullCharacter"),28)
            return
        else
            local function rewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.giftbagget and sData.data.giftbagget.reward then
                        local award=FormatItem(sData.data.giftbagget.reward) or {}
                        for k,v in pairs(award) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                        local rewardInfo = sData.data.giftbagget.cardInfo
                        local title = ""
                        local desc = ""
                        if rewardInfo and type(rewardInfo)=="table" then
                            title = rewardInfo.title
                            desc = rewardInfo.desc
                        end
                        if award and SizeOfTable(award)>0 then
                            smallDialog:showRewardItemDialog("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum+1,award,title,desc,nil)
                        end
                    end
                    if callBackHandler~=nil then
                        callBackHandler(targetStr)
                    end
                    if self.sureItem then
                        self.sureItem:setEnabled(false)
                    end
                    self:close()
                end
            end
            socketHelper:giftbagGet(targetStr,rewardCallback)
        end
    end
    self.sureItem=GetButtonItem6("newUI_btn5.png",rewardHandler,getlocal("code_gift"),G_getLS(22,18))
    local sureMenu=CCMenu:createWithItem(self.sureItem);
    sureMenu:setPosition(ccp(size.width/2,90))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(sureMenu)
    
    if base.publicNumber == 1 then
        local descLbTb = {}
        local is3K = false
        if string.sub(G_curPlatName(),1,4) == "9003" then
          is3K = true
        end

        for i=1,2 do
            local descStr
            if i == 1 then
                descStr = getlocal("publicNumber_title")
            else
                --平台判定
                if is3K == true then
                  descStr = getlocal("publicNumber_3k_des"..(i-1))
                else
                  descStr = getlocal("publicNumber_lianyun_des"..(i-1))
                end
            end
            local descLb=GetTTFLabelWrap(descStr,G_t6,CCSize(size.width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            descLbTb[i] = descLb
        end
          -- 需要刷新的数据
        self.refreshData={}
        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(descLbTb)
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize = size
                local descLb = descLbTb[idx+1]
                tmpSize.height = descLb:getContentSize().height + 5
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local descLb = descLbTb[idx+1]
                descLb:setAnchorPoint(ccp(0,0))
                descLb:setPosition(ccp(20,5))
                -- descLb:setColor(G_ColorGreen)
                cell:addChild(descLb)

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
        self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-10,200),nil)
        self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.refreshData.tableView:setAnchorPoint(ccp(0,0))
        self.refreshData.tableView:setPosition(ccp(5,140))
        self.refreshData.tableView:setMaxDisToBottomOrTop(50)
        self.bgLayer:addChild(self.refreshData.tableView,2)
    end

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

--战力增长，数字从number1变到number2的特效
function smallDialog:initPowerChangeEffect(number1,number2,posX,posY,paramTb)
    self.isTouch=false
    self.isUseAmi=true
    self.type="powerchangeeffect"
    local str1=G_getNumberString(number1)
    local str2=G_getNumberString(number2)
    --如果数字1大于数字2, 那么数字变化趋势是减少, 否则就是增加
    if(number1>number2)then
        self.powerChangeFlag=0
        self.powerChangeStrlen=string.len(str1)
    else
        self.powerChangeFlag=1
        self.powerChangeStrlen=string.len(str2)
    end
    --如果数字位数大于五位, 那就所有数字一起转, 否则就是一位一位地转
    if(number2>=100000)then
        self.powerChangeRollTogether=true
    else
        self.powerChangeRollTogether=false
    end
    self.powerChangeStart=number1
    self.powerChangeEnd=number2
    self.powerChangeStartTb={}
    self.powerChangeEndTb={}
    self.powerChangeTmpTb={}
    self.powerChangeFlagTb={}
    for i=1,self.powerChangeStrlen do
        self.powerChangeFlagTb[i]=0
    end
    local length=string.len(str1)
    for i=1,length do
        local num=tonumber(string.sub(str1,0-i,0-i))
        table.insert(self.powerChangeStartTb,num)
        table.insert(self.powerChangeTmpTb,num)
    end
    length=string.len(str2)
    for i=1,length do
        table.insert(self.powerChangeEndTb,tonumber(string.sub(str2,0-i,0-i)))
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local function nilFunc(hd,fn,idx)
    end
    self.dialogLayer=CCLayer:create()
    self.bgLayer=self.dialogLayer
    
    local lb=GetBMLabel(str1,G_GoldFontSrc,24)
    lb:setAnchorPoint(ccp(0,0.5))
    lb:setScale(0.7)
    self.powerChangeLb=lb
    self.bgLayer:addChild(lb)

    local preStr = getlocal("showAttackRank")
    if paramTb and paramTb.preStr then
        preStr = paramTb.preStr
    end
    local prefixLb=GetTTFLabel(preStr,G_getLS(40,30))
    prefixLb:setColor(G_ColorYellowPro2)
    prefixLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(prefixLb)

    if paramTb and paramTb.addPreBBg == true then
        local bg = G_addSp(prefixLb, ccp(0, G_getH(prefixLb)/2), "newUI_label_blackBg3.png", {anchorCcp=ccp(0, 0.5), childNum=-1})
        bg:setScaleX((G_getW(prefixLb) + 30)/G_getW(bg))
    end

    local totalWidth=lb:getContentSize().width*lb:getScale()+prefixLb:getContentSize().width+10
    if(posX~=nil and posY~=nil)then
        prefixLb:setPosition(ccp(posX-totalWidth/2,posY))
        lb:setPosition(ccp(posX+totalWidth/2-lb:getContentSize().width*lb:getScale(),posY))
    else
        prefixLb:setPosition(ccp((G_VisibleSizeWidth-totalWidth)/2,G_VisibleSizeHeight/2))
        lb:setPosition(ccp((G_VisibleSizeWidth+totalWidth)/2-lb:getContentSize().width*lb:getScale(),G_VisibleSizeHeight/2))
    end

    sceneGame:addChild(self.dialogLayer,9)

    local function onScaleShow()
        self.fastTickIndex=0
        base:addNeedRefresh(self)
    end
    local callFunc=CCCallFunc:create(onScaleShow)
    local scaleTo1=CCScaleTo:create(0.2, 0.8);
    local scaleTo2=CCScaleTo:create(0.1, 0.7);
    local delay=CCDelayTime:create(0.5)
    local acArr=CCArray:create()
    acArr:addObject(scaleTo1)
    acArr:addObject(scaleTo2)
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.powerChangeLb:runAction(seq)

    table.insert(G_SmallDialogDialogTb,self)
end

--设置dialogLayer触摸优先级
function smallDialog:setTouchPriority(p)
    self.dialogLayer:setTouchPriority(p)
end
--特殊处理
function smallDialog:userHandler()

end

--显示面板,加效果
function smallDialog:show()
    -- if self.isSizeAmi==true then
    if self.bgSize ~= nil then
        self.bgLayer:setScaleY(100/self.bgSize.height)
        local function callBack()
            base:cancleWait()
        end
        local callFunc=CCCallFunc:create(callBack)

        local scaleTo1=CCScaleTo:create(0.15,1,1)

        local acArr=CCArray:create()
        acArr:addObject(scaleTo1)
        acArr:addObject(callFunc)

        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)

    elseif self.isUseAmi~=nil then
       local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
       local function callBack()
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
    elseif self.isUseMoveAmi==true then
        self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,-G_VisibleSize.height/2))
        local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
        local function callBack()
            base:cancleWait()
        end
        local callFunc=CCCallFunc:create(callBack)
        local acArr = CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
   
   table.insert(G_SmallDialogDialogTb,self)
end

function smallDialog:showSearchForDialog(layerNum)
      local sd=smallDialog:new()
      sd:initSearchForDialog(layerNum)
      return sd
end

function smallDialog:initSearchForDialog(layerNum)
    self.isTouch=istouch
    self.isUseAmi=isuseami

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHandler)
    self.dialogLayer=CCLayer:create()

    local size=CCSizeMake(550,500)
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
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local iconSp=CCSprite:createWithSpriteFrameName("Icon_buff2.png")
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(40,dialogBg:getContentSize().height-150)
    dialogBg:addChild(iconSp,6)

    local verticalLine = CCSprite:createWithSpriteFrameName("LineCross.png")
    --verticalLine:setScaleX(bgH/verticalLine:getContentSize().width)
    verticalLine:setPosition(ccp(dialogBg:getContentSize().width/2 ,dialogBg:getContentSize().height-230))
    dialogBg:addChild(verticalLine,2)
    
    local titleLb=GetTTFLabel(getlocal("sample_prop_name_409"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
    dialogBg:addChild(titleLb)
    local realalign,realValign=kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter
    if align~=nil then
        realalign=align
    end
    if valign~=nil then
        realValign=valign
    end
    local contentLb=GetTTFLabelWrap(getlocal("sample_prop_des_409"),25,CCSize(300,0),realalign,realValign)
    contentLb:setAnchorPoint(ccp(0,0.5))
    --contentLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height-contentLb:getContentSize().height/2-50))
    contentLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY()))
    dialogBg:addChild(contentLb)

    local serLb=GetTTFLabel(getlocal("spyRadarSerch"),30)
    serLb:setAnchorPoint(ccp(0,0.5))
    serLb:setColor(G_ColorGreen)
    serLb:setPosition(ccp(20,dialogBg:getContentSize().height-260))
    dialogBg:addChild(serLb)

    local serNoteLb=GetTTFLabel(getlocal("spyRadarSerchNote"),24)
    serNoteLb:setAnchorPoint(ccp(0,0.5))
    serNoteLb:setColor(G_ColorRed)
    serNoteLb:setPosition(ccp(20,dialogBg:getContentSize().height-370))
    dialogBg:addChild(serNoteLb)
    
    
    local nameStr=""
    
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if nameStr=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,6,G_ColorRed)
            do 
                return
            end
        end

        local function callSure()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data~=nil and sData.data.location~=nil then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("successSerch",{sData.data.location.nickname,sData.data.location.x,sData.data.location.y}),30)
                        
                    end

                end
                            
            end
            socketHelper:useProc(409,nil,callbackUseProc,nil,nameStr)
            self:close()
        end

        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callSure,getlocal("dialog_title_prompt"),getlocal("serchSure",{nameStr}),nil,layerNum+1)
        
        
    end
    local leftStr=getlocal("alliance_list_scene_search")
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,leftStr,25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(dialogBg:getContentSize().width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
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

    

    local function tthandler()
    
    end
    local function callBackUserNameHandler(fn,eB,str,type)
       if str~=nil then
           nameStr=str
           nameStr=G_stringGsub(nameStr," ","")
        end            
    end
    
    local accountBox=LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),tthandler)
    accountBox:setContentSize(CCSize(445,60))
    accountBox:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-320))
    dialogBg:addChild(accountBox)

    local lbSize=25
    
    local targetBoxLabel=GetTTFLabel("",lbSize)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,accountBox:getContentSize().height/2))
    local customEditAccountBox=customEditBox:new()
    local length=12
    customEditAccountBox:init(accountBox,targetBoxLabel,"inputNameBg.png",nil,-(layerNum-1)*20-4,length,callBackUserNameHandler,nil,nil)



end

-- 显示超级装备分解所能获得的道具提示小面板
-- param award:分解获得道具
-- param callback:点击确定分解的回调
function smallDialog:showSuperEquipDecomposeReward(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack,highNum)
    local sd=smallDialog:new()
    sd:initSuperEquipDecomposeReward(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack,highNum)
    return sd
end

function smallDialog:initSuperEquipDecomposeReward(bgSrc,size,fullRect,inRect,isuseami,layerNum,award,title,desc,callBack,highNum)
    
    self.isTouch=nil
    self.isUseAmi=isuseami
    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    local tdHeight = size.height
    tdHeight = tdHeight + math.floor(SizeOfTable(award)/5)*150
    self.bgSize.height = tdHeight

    self.bgLayer:setContentSize(CCSizeMake(size.width,self.bgSize.height))
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:userHandler()

    local fontSize = 35
    if G_getCurChoseLanguage()~="cn" then
        fontSize = 30
    end
    -- 礼包名称
    local titleStr = getlocal("bulksale")
    if title and title~="" then
        titleStr = title
    end
    local titleLb=GetTTFLabelWrap(titleStr,26,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,self.bgLayer:getContentSize().height-23))
    self.bgLayer:addChild(titleLb,1)
    titleLb:setColor(G_tabTitleColorSelected)
    
    fontSize = 25
    if G_getCurChoseLanguage()~="cn" then
        fontSize = 22
        if G_isIOS()==false then
            fontSize = fontSize - 2
        end
    end
    -- 礼包描述
    local descStr = getlocal("superEquip_bulk_sale_prompt",{0})
    if desc and desc~="" then
        descStr = desc
    end
    local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(size.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(30,self.bgLayer:getContentSize().height-80))
    self.bgLayer:addChild(descLb,1)

    if (award and SizeOfTable(award)>0) then
        if award then
            local awardNum = SizeOfTable(award)
            local awardHeight = descLb:getPositionY()-descLb:getContentSize().height-35
            local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ( ... ) end)
            awardBg:setContentSize(CCSizeMake(size.width-4,150*math.ceil(awardNum/4)))
            awardBg:setAnchorPoint(ccp(0.5,1))
            awardBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,awardHeight+20))
            self.bgLayer:addChild(awardBg,1)
            for k,v in pairs(award) do
                if v and v.name and v.num then
                    local awidth = 30+((k-1)%4)*132
                    local iconSize = 80
                    local aheight = awardHeight - math.floor((k-1)/4)*(iconSize+50)
                    local icon,scale = G_getItemIcon(v,iconSize,true,layerNum)
                    if icon then
                        icon:setAnchorPoint(ccp(0,1))
                        icon:setPosition(ccp(awidth,aheight))
                        icon:setTouchPriority(-(layerNum-1)*20-3)
                        self.bgLayer:addChild(icon,1)
                        icon:setScale(scale)
                    end
                    local numLable = GetTTFLabel("x"..FormatNumber(v.num),25)
                    numLable:setAnchorPoint(ccp(0.5,1))
                    numLable:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width*scale/2,icon:getPositionY()-icon:getContentSize().height*scale-5))
                    self.bgLayer:addChild(numLable,1)
                end
            end
        end
    end


    --取消
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         self:close()
    end

    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",cancleHandler,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
       
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local cancleItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",cancleHandler,2,getlocal("cancel"),G_t10)
    local cancleMenu=CCMenu:createWithItem(cancleItem)
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if highNum and highNum>0 then
            self:close()
            local function onConfirm()
                if callBack then
                    callBack()
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("superEquip_decompose_high_prompt",{highNum,getlocal("superEquip_tab_title_4")}),nil,layerNum+1)
        else
            if callBack then
                callBack()
            end
            self:close()
        end
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("confirm"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(sureMenu)

    if self.isUseAmi then
        self:show()
    end
    
    local function closeHandler()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,closeHandler)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

-- 设置部队战术调整弹板
function smallDialog:showPrepareForBattleSD(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callBack)
    local sd=smallDialog:new()
    sd:initPrepareForBattleSD(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callBack)
    return sd
end

function smallDialog:initPrepareForBattleSD(bgSrc,size,fullRect,inRect,isuseami,layerNum,title,callBack)
    self.isTouch=nil
    self.isUseAmi=isuseami

    spriteController:addPlist("public/prepareForBattle/prepareForBattle.plist")
    spriteController:addTexture("public/prepareForBattle/prepareForBattle.pvr.ccz")

    local playerLv = playerVoApi:getPlayerLevel()

 -- 关闭按钮
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         CCTextureCache:sharedTextureCache():removeTextureForKey("public/defenceEnemy/acDE_tab1Banner.jpg")

         spriteController:removePlist("public/prepareForBattle/prepareForBattle.plist")
         spriteController:removeTexture("public/prepareForBattle/prepareForBattle.pvr.ccz")

         self:close()
    end
    self.bgLayer,self.dialogLayer=G_getSmallDialogBase(640, size.height+60, title or "", cancleHandler, layerNum, 4)

    self.bgSize=size

    self:userHandler()

    -- 半透明背景
    local bannerbkg=G_addScale9Sp(self.bgLayer, G_getC(self.bgLayer), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 4, self.bgSize.height-50-20), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1, opacity=180} )
    
    -- banner
    local sy = G_getH(bannerbkg)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bkg =CCSprite:create("public/prepareForBattle/prepareForBattle_top_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg:setAnchorPoint(ccp(0, 1))
    bkg:setPosition(ccp(0, sy))
    bannerbkg:addChild(bkg, 2)
    local topHeight = G_getH(bkg)
    local topWidth = G_getW(bkg)

    -- 描述
    G_addWrapLb(bkg, ccp(topWidth/2, topHeight - 7), getlocal("prepareForBattle_desc"), 20, topWidth - 10, {anchorCcp=ccp(0.5, 1), lbType="center"})

    local fontSize = G_getLS(20, 16)

    -- 按钮
    -- 军装
    local function openArmyUniform()
        playerVoApi:showPlayerDialog(4, layerNum + 1)
    end

    -- 装备核心
    local function openDomainTechPerson()
        if allianceVoApi:checkIsHasAlliance()==false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_unitepower_tab1_lb5"), 28)
            do return end
        end
        domainTechVoApi:showDomainTechPersonDialog(layerNum + 1)
    end

    -- 精英战舰
    local function openEliteShip()
        -- eliteShipVoApi:showMainDialog(layerNum)
        eliteShipVoApi:showCenterDialog(layerNum + 1)
    end

    -- 战争指挥部
    local function openWarDirector()
        if warDirectorVoApi:getBuildLevel()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("warDirect_unlockPrompt"), 28)
            do return end
        end

        warDirectorVoApi:showMainDialog(layerNum + 1, 1)
    end

    -- 异星武器
    local function openAlienWeapon()
        alienWeaponVoApi:showAlienWeaponMainDialog(layerNum+1)
    end

    -- 异星宝石
    local function openAlienStone()
        alienWeaponStoneVoApi:showAlienStoneDialog(layerNum+1)
    end

    local funcData = {
        -- 军装
        {key="armyUniform", btnStr=getlocal("armyUniform_title"), btnFun=openArmyUniform, btnPic="enter_banner_armyUniform.jpg", openLv=armyUniformVoApi:getConfig()["openLv"]},
        -- 核心装备
        {key="domainTechPerson", btnStr=getlocal("domainTech_person_btn3"), btnFun=openDomainTechPerson, btnPic="enter_banner_domainTech.jpg", openLv=domainTechVoApi:getConfig("openLv")},
        -- 精英战舰
        {key="eliteShip", btnStr=getlocal("eliteShip_function1"), btnFun=openEliteShip, btnPic="enter_banner_eliteShip.jpg", openLv=eliteShipVoApi:getOpenLevel()},
        -- 战争指挥部
        {key="warDirector", btnStr=getlocal("warDirect_tab1"), btnFun=openWarDirector, btnPic="enter_banner_warDirector.jpg", openLv=warDirectorVoApi:getOpenLevel()},
        --异星武器
        {key="alienWeapon", btnStr=getlocal("alienWeapon"), btnFun=openAlienWeapon, btnPic="enter_banner_alienWeapon.jpg", openLv=alienWeaponCfg.funcOpenLv},
        -- 异星宝石
        {key="alienStone", btnStr=getlocal("aw_stone"), btnFun=openAlienStone, btnPic="enter_banner_alienStone.jpg", openLv=alienStoneCfg.others.unlocklevel},
    }

    local function sortFunc(a,b)
        if a and b and a.openLv and b.openLv then
            return tonumber(a.openLv)<tonumber(b.openLv)
        end
    end
    table.sort(funcData,sortFunc)

    -- 是否显示
    for k, v in pairs(funcData) do
        local isClose = false
        if v.key == "armyUniform" and base.armyUniformSwitch ~= 1 then
            isClose = true
        elseif v.key == "domainTechPerson" and base.domainTechSwitch ~= 1 then
            isClose = true
        elseif v.key == "eliteShip" and base.eliteShipSwitch ~= 1 then
            isClose = true
        elseif v.key == "warDirector" and base.warDirectorSwitch ~= 1 then
            isClose = true
        elseif v.key == "alienWeapon" and base.alienWeaponSwitch ~= 1 then
            isClose = true
        elseif v.key == "alienStone" and base.alienStoneSwitch ~= 1 then
            isClose = true
        end
        if isClose == true then
            table.remove(funcData, k)
        end
    end

    -- 放置按钮
    local showNum = SizeOfTable(funcData) -- 实际显示的按钮总个数
    local oneRowNum = 2
    local btnIntervalX = 10
    local btnIntervalY= 5
    local btnW = 250
    local btnH = 114
    local beginX = 10 + btnW/2
    local beginY = bkg:getPositionY() - topHeight - 10 - btnH/2
    for i = 1, showNum do
        -- 锚点(0.5,0.5)
        local posX = (i%oneRowNum == 0) and beginX + (oneRowNum - 1) * (btnIntervalX + btnW) or beginX + (i%oneRowNum - 1) * (btnIntervalX + btnW)
        local posY = beginY - (math.ceil(i/oneRowNum) - 1) * (btnH + btnIntervalY)

        local key = funcData[i].key
        local btnStr = funcData[i].btnStr
        local btnPicStr = funcData[i].btnPic
        local openLv = funcData[i].openLv
        local function touchHandler() -- 跳转
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if openLv and playerLv < openLv then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("exchangeGrade", {openLv}), 28)
            else
                if funcData[i].btnFun then
                    funcData[i].btnFun()
                end
            end
        end
        
        local btnItem = G_addBtn(bannerbkg, layerNum, ccp(posX, posY), "", btnPicStr, btnPicStr, touchHandler, {anchorCcp=ccp(0.5, 0.5), touchNum=3, childNum=3})
        G_addWrapLb(btnItem, ccp(btnW - 5, 5), btnStr, 20, btnW - 10, {anchorCcp=ccp(1, 0), lbType="right", childNum=4})
    end


    if self.isUseAmi then
        self:show()
    end
    
    return self.dialogLayer
end

-- 远征军连续两次没通关减低难度提示弹板
function smallDialog:showExpeditionDownGradeSD(bgSrc,size,fullRect,inRect,callBack,title,content,subContent,isuseami,layerNum,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose)
    local sd=smallDialog:new()
    sd:initExpeditionDownGradeSD(bgSrc,size,fullRect,inRect,callBack,title,content,subContent,isuseami,layerNum,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose)
    return sd
end

function smallDialog:initExpeditionDownGradeSD(bgSrc,size,fullRect,inRect,callBack,title,content,subContent,isuseami,layerNum,cancleCallBack,leftBtnStr,rightBtnStr,isShowClose)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    local function touchHandler()
    
    end
    bgSrc = "aD_smallBg.png"
    inRect = CCRect(134,100,2,1)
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

    if isShowClose==true then
        local function close()
            PlayEffect(audioCfg.mouseClick)
            return self:close()
        end
        local closeBtnItem
        if bgSrc == "aD_smallBg.png" then
          closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
        else
          closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
        end

        closeBtnItem:setPosition(0,0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
        self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width,size.height-closeBtnItem:getContentSize().height))
        dialogBg:addChild(self.closeBtn)
    end
    
    
    local titleLb = GetTTFLabel(title,26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-27))
    dialogBg:addChild(titleLb)
    titleLb:setColor(G_subTabTitleColorSelected)
  
    local function nilFunc()
    end
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSizeMake(size.width-4,size.height-190))
    blackBg:setAnchorPoint(ccp(0,0))
    dialogBg:addChild(blackBg)
    blackBg:setPosition(ccp(2,120))

    local blackBgWidth = G_getW(blackBg)
    local blackBgHeight = G_getH(blackBg)

    local fontSize = G_t5
    
    local contentPosY = size.height/2
    if bgSrc == "aD_smallBg.png" then
        contentPosY = 150 + (size.height - 190)/2  
    end

    -- 上面的内容
    local contentLb = G_addWrapLb(blackBg, ccp(blackBgWidth/2, blackBgHeight - 20), content, fontSize, blackBgWidth - 45, {anchorCcp=ccp(0.5, 1), lbType="left"})

    -- 补充内容
    local subContentLb = G_addWrapLb(blackBg, ccp(blackBgWidth/2, contentLb:getPositionY() - G_getH(contentLb) - 40), subContent, 20, G_getW(contentLb), {anchorCcp=ccp(0.5, 1), lbType="center", fColor=G_ColorOrange})
    
    --取消
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if cancleCallBack~=nil then
            cancleCallBack()
         end
         self:close()
    end
    local cancleItem
    if rightBtnStr and rightBtnStr~="" then
        if  cancleCallBack~=nil then
            cancleItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",cancleHandler,2,rightBtnStr,G_t8)
        else
            cancleItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",cancleHandler,2,rightBtnStr,G_t8)
        end
    else
        cancleItem=GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",cancleHandler,2,getlocal("cancel"),G_t10)
    end
    -- local cancleItem=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",cancleHandler,2,rightStr,25)
    local cancleMenu=CCMenu:createWithItem(cancleItem);
    cancleMenu:setPosition(ccp(size.width-120,60))
    cancleMenu:setTouchPriority(-(layerNum-1)*20-2);
    dialogBg:addChild(cancleMenu)
    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if callBack~=nil then
          callBack()
        end
        self:close()
    end
    local leftStr=getlocal("ok")
    if leftBtnStr and leftBtnStr~="" then
        leftStr=leftBtnStr
    end
    local sureItem=GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",sureHandler,2,leftStr,G_t8)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(120,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-2);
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

--添加处理上下遮挡层
function smallDialog:addForbidSp(parent,rect,layerNum)
    local function forbidClick()

    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
    topforbidSp:setAnchorPoint(ccp(0,0))
    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    local topY
    local topHeight
    local tvX,tvY
    if self.refreshData and self.refreshData.tableView then
        tvX,tvY=self.refreshData.tableView:getPosition()
        topY=tvY+self.refreshData.tableView:getViewSize().height
        topHeight=rect.height-topY
    else
        topHeight=0
        topY=0
    end
    topforbidSp:setContentSize(CCSize(rect.width,topHeight))
    topforbidSp:setPosition(0,topY)
    parent:addChild(topforbidSp)
    if tvY then
        bottomforbidSp:setContentSize(CCSizeMake(rect.width,tvY))
        parent:addChild(bottomforbidSp)
    end
    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
end


function smallDialog:setDisplay(bool)
    if self and self.dialogLayer then
        if bool==true then
            self.dialogLayer:setVisible(true)
        else
            self.dialogLayer:setVisible(false)
        end
    end
end

function smallDialog:dispose()

    self.dialogNameStr = nil
end

-- 检查是否可以刷新界面内容
function smallDialog:checkCanRefresh()
    if self.isCloseing == true then
        return false
    end
    if self.dialogLayer ~= nil and tolua.isnull(self.dialogLayer) == true then
        return false
    end
    return true
end

function smallDialog:close()
    if self.isCloseing==true then
        do return end
    end
    if self.isCloseing==false then
        self.isCloseing=true
    end
    if (self.isUseAmi~=nil and self.bgLayer~=nil) or self.closeUseAmi==true then
        local function realClose()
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

function smallDialog:realClose()
    self:dispose()
    base.allShowedSmallDialog=base.allShowedSmallDialog-1
    if base.allShowedSmallDialog<0 then
        base.allShowedSmallDialog=0
    end
    for k,v in pairs(G_SmallDialogDialogTb) do
        if v==self then
            v=nil
            G_SmallDialogDialogTb[k]=nil
        end
    end
    G_AllianceDialogTb["chatSmallDialog"]=nil
    base:removeFromNeedRefresh(self)
    if self.dialogLayer and tolua.cast(self.dialogLayer,"CCLayer") and self.dialogLayer.removeFromParentAndCleanup then
        self.dialogLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer=nil
    self.dialogLayer=nil
    self.bgSize=nil
    if self.refreshData~=nil then
        for k,v in pairs(self.refreshData) do
            self.refreshData[k]=nil
        end
    end
    self.refreshData=nil
    self.message=nil
    self.isUseAmi=nil
    self.type=nil
    self.isCloseing = nil
    self=nil
end

