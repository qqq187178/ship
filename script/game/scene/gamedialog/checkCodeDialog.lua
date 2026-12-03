--反外挂验证面板
checkCodeDialog=smallDialog:new()
function checkCodeDialog:new(target,checkType,endTs,sucCallBack,isRebel)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight = 600 

    self.targetData = target   

    self.checkType=checkType -- 验证类型（计算验证   题库验证）
    self.endTs = endTs--此次验证的结束时间

    self.questionBgSp = nil
    self.questionLb = nil --问题文字
    self.cdLb = nil--CD时间
    self.iconTb = nil--答案图片
    self.sucCallBack = sucCallBack--验证成功的回调
    self.isRebel = isRebel --是否是侦查海盗
    return nc
end

function checkCodeDialog:init(layerNum)
  self.layerNum=layerNum

  local function nilFunc()
  end

  local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
  dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
  dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
  self.bgLayer=dialogBg

  self.dialogLayer=CCLayer:create()
  self.dialogLayer:addChild(self.bgLayer,2)
  self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
  self.dialogLayer:setBSwallowsTouches(true)
  self:show()

  local titleFontSize = 40

  self.titleLb=GetTTFLabel(getlocal("checkCode2_title"),titleFontSize)
  self.titleLb:setAnchorPoint(ccp(0.5,0.5))
  self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
  dialogBg:addChild(self.titleLb)

  local posY = self.dialogHeight - 100 - 20

  local contentBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(99,16,2,2),function()end)
  contentBgSp:setContentSize(CCSizeMake(self.dialogWidth-40,60))
  contentBgSp:setAnchorPoint(ccp(0.5,1))
  contentBgSp:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(contentBgSp)

  local contentLb=GetTTFLabelWrap(getlocal("checkCode2_selectTip"),G_getLS(24,18),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  contentLb:setAnchorPoint(ccp(0.5,0.5))
  contentLb:setPosition(getCenterPoint(contentBgSp))
  contentBgSp:addChild(contentLb)
  contentLb:setColor(G_ColorYellowPro)

  posY = posY - contentBgSp:getContentSize().height - 20

  local posType = 0
  local start = string.find(self.checkType,"=")
  if start and start>1 then
      posType = 1
  end


  self.questionBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",CCRect(10,10,1,1),nilFunc)
  self.questionBgSp:setAnchorPoint(ccp(0.5,1))
  self.questionBgSp:setPosition(ccp(self.dialogWidth/2,posY))
  dialogBg:addChild(self.questionBgSp)

  self.questionLb=GetTTFLabel(self.checkType,26)
  if posType == 1 then
    self.questionBgSp:setContentSize(CCSize(200,60))
  else
    self.questionBgSp:setContentSize(CCSize(self.questionLb:getContentSize().width + 20,60))
  end
  self.questionLb:setAnchorPoint(ccp(0.5,0.5))
  self.questionLb:setPosition(ccp(self.dialogWidth/2,posY - self.questionBgSp:getContentSize().height/2))
  dialogBg:addChild(self.questionLb)

  posY = posY - self.questionBgSp:getContentSize().height - 20

  self.iconTb = {}
  for i=1,4 do
    local function onClickIcon(object,fn,tag)
      self:toCheckCode(tag)
    end
    local icon = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),onClickIcon)
    icon:setTag(i)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    if posType == 1 then
      icon:setContentSize(CCSizeMake(156,52))
      icon:setPosition(ccp(self.dialogWidth/2+120 - 240 * (i % 2),230 - (math.ceil(i/2)-1) * 100))
    else
      icon:setContentSize(CCSizeMake(296,52))
      icon:setPosition(ccp(self.dialogWidth/2,290 - (i-1) * 60))
    end
    dialogBg:addChild(icon)
    table.insert(self.iconTb,icon)

    local function onLoadIcon(fn,sp)
      if sp then
        sp:setPosition(getCenterPoint(icon))
        sp:setTag(1)
        icon:addChild(sp)
      end
    end
    local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/captcha/get?"
    httpUrl = httpUrl.."zoneid="..base.curZoneID.."&uid="..playerVoApi:getUid().."&img="..i.."&ts="..base.serverTime
    LuaCCWebImage:createWithURL(httpUrl,onLoadIcon)
  end

  local cdTs = self.endTs-base.serverTime
  if cdTs < 0 then
    cdTs = 0
  end
  self.cdLb=GetTTFLabelWrap(getlocal("checkCode2_cd",{G_getCountdownTimeStr(cdTs)}),22,CCSize(self.dialogWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
  self.cdLb:setAnchorPoint(ccp(0.5,0.5))
  self.cdLb:setPosition(ccp(self.dialogWidth/2,60))
  dialogBg:addChild(self.cdLb)
  self.cdLb:setColor(G_ColorGreenLine)

  --遮罩层
  local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
  touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
  touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  touchDialogBg:setOpacity(180)
  touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
  self.dialogLayer:addChild(touchDialogBg,1)
      
  sceneGame:addChild(self.dialogLayer,layerNum)
  self.dialogLayer:setPosition(ccp(0,0))
  base:addNeedRefresh(self)
end

function checkCodeDialog:update()
    self.questionLb:setString(self.checkType)
    local posType = 0
    local start = string.find(self.checkType,"=")
    if start and start>1 then
        posType = 1
    end
    if posType == 1 then
      self.questionBgSp:setContentSize(CCSize(200,60))
    else
      self.questionBgSp:setContentSize(CCSize(self.questionLb:getContentSize().width + 20,60))
    end
    for i=1,4 do
      local icon = self.iconTb[i]
      if posType == 1 then
        icon:setContentSize(CCSizeMake(156,52))
        icon:setPosition(ccp(self.dialogWidth/2+120 - 240 * (i % 2),230 - (math.ceil(i/2)-1) * 100))
      else
        icon:setContentSize(CCSizeMake(296,52))
        icon:setPosition(ccp(self.dialogWidth/2,290 - (i-1) * 60))
      end
      local sp = tolua.cast(icon:getChildByTag(1),"CCSprite")
      if sp then
        sp:removeFromParentAndCleanup(true)
      end
      local function onLoadIcon(fn,sp)
        if sp then
          sp:setPosition(getCenterPoint(self.iconTb[i]))
          sp:setTag(1)
          self.iconTb[i]:addChild(sp)
        end
      end
      local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/api/captcha/get?"
      httpUrl = httpUrl.."zoneid="..base.curZoneID.."&uid="..playerVoApi:getUid().."&img="..i.."&ts="..base.serverTime
      LuaCCWebImage:createWithURL(httpUrl,onLoadIcon)
    end
end

function checkCodeDialog:tick()
  if base.serverTime < self.endTs then
    self.cdLb:setString(getlocal("checkCode2_cd",{G_getCountdownTimeStr(self.endTs - base.serverTime)}))
  else
    self:toCheckCode()
  end
end


function checkCodeDialog:toCheckCode(captchaIndex)
    local function mapScoutHandler(fn,data)
        local cresult,retTb=base:checkServerData(data)
        if cresult==true then
            --验证成功,显示侦查数据
            if retTb.data.mail then
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("checkCode2_success"),30)
              if retTb.data.captchaReward then
                local award=FormatItem(retTb.data.captchaReward) or {}
                G_showRewardTip(award)
              end
              if self.sucCallBack then
                self.sucCallBack(retTb.data.mail)
              end
              self:close()
            elseif retTb.data.captcha == true and retTb.data.question and retTb.data.captchaTs then
              --第一次验证失败
              self.checkType = retTb.data.question
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("checkCode2_tip1"),30)
              self.endTs = tonumber(retTb.data.captchaTs)
              self.cdLb:setString(getlocal("checkCode2_cd",{G_getCountdownTimeStr(self.endTs - base.serverTime)}))
              self:update()
            else
              --第二次验证失败
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("checkCode2_tip2"),30)
              self:close()
            end
        end 
    end
    statisticsHelper:behaviorEvents({},1,1,"other_saokuang_1")
    if self.isRebel == true then
      socketHelper:mapRebelscout(self.targetData,mapScoutHandler,tonumber(captchaIndex))
    else
      socketHelper:mapScout(self.targetData,mapScoutHandler,tonumber(captchaIndex))
    end
end

function checkCodeDialog:dispose()
  self.dialogWidth = nil
  self.dialogHeight=nil 

  self.targetData = nil   

  self.checkType=nil
  self.endTs = nil
  self.questionBgSp = nil
  self.questionLb = nil
  self.cdLb = nil
  self.iconTb = nil
  self.sucCallBack = nil
  self.isRebel = nil
  self = nil
end




