acSilentHunterTab2 ={}
function acSilentHunterTab2:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    return nc
end

function acSilentHunterTab2:init()
  self.bgLayer=CCLayer:create()

  local tvH=self.bgLayer:getContentSize().height-210
  self.cellHeight=185
  self.taskTb=acSilentHunterVoApi:getCurrentTaskState()
  self.cellNum=SizeOfTable(self.taskTb)

  local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
  backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,tvH+10))
  backSprie:setAnchorPoint(ccp(0.5,0))
  backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
  self.bgLayer:addChild(backSprie)

  local function callBack(...)
       return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  local height=0;
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,tvH),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setPosition(ccp(30,40))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)

  return self.bgLayer
end

function acSilentHunterTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then    
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-40,self.cellHeight)
    return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 2, 2),function()end)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-80,self.cellHeight-5))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(10,5))
        cell:addChild(backSprie)

        local valueTb=self.taskTb[idx+1].value

        G_dayin(self.taskTb[idx+1])
        -- 任务类型
        local typeStr=valueTb.key
        local titleStr=getlocal("activity_chunjiepansheng_" .. typeStr .. "_title",{self.taskTb[idx+1].haveNum,valueTb.needNum})

        -- 任务描述
        local lbStarWidth=20
        local titleLb=GetTTFLabelWrap(titleStr,25,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0,1))
        titleLb:setColor(G_ColorYellowPro)
        titleLb:setPosition(ccp(lbStarWidth,backSprie:getContentSize().height-15))
        backSprie:addChild(titleLb,1)

        local desH=(self.cellHeight - titleLb:getContentSize().height-30)/2

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        -- 奖励展示
        local rewardItem=FormatItem(valueTb.reward,nil,true)
        local taskW=0
        local flashTb=acSilentHunterVoApi:getFlash_task()[typeStr]

        for k,v in pairs(rewardItem) do
          local icon = G_getItemIcon(v,80,true,self.layerNum+1,checkTvScroll,self.tv,nil,nil,nil)
          icon:setTouchPriority(-(self.layerNum-1)*20-2)
          backSprie:addChild(icon)
          icon:setAnchorPoint(ccp(0,0.5))
          icon:setPosition(k*100-80, desH)
          local scale=80/icon:getContentSize().width
          icon:setScale(scale)
          taskW=k*100

          local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
          numLabel:setAnchorPoint(ccp(1,0))
          numLabel:setPosition(icon:getContentSize().width-5, 5)
          numLabel:setScale(1/scale)
          icon:addChild(numLabel,1)

          G_addRectFlicker2(icon,1/scale,1/scale,flashTb[k],"b",nil,10)

        end

        local index=self.taskTb[idx+1].index
        if index>10000 then -- 已完成(已领取)
          local p1Sp=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
          backSprie:addChild(p1Sp)
          p1Sp:setPosition(ccp(backSprie:getContentSize().width-90,backSprie:getContentSize().height/2-10))
        elseif index>1000 then -- 未完成
            local function goTiantang()
              if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                  if G_checkClickEnable()==false then
                      do
                          return
                      end
                  else
                      base.setWaitTime=G_getCurDeviceMillTime()
                  end

                  G_goToDialog(valueTb.key,4,true)
              end

            end
            local goItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",goTiantang,nil,getlocal("activity_heartOfIron_goto"),25)
            -- goItem:setScale(0.8)
            local goBtn=CCMenu:createWithItem(goItem);
            goBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            goBtn:setPosition(ccp(backSprie:getContentSize().width-90,backSprie:getContentSize().height/2-20))
            backSprie:addChild(goBtn)
        else
          local function rewardTiantang()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

              local function callBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                  if sData.data.silentHunter then
                    acSilentHunterVoApi:updateSpecialData(sData.data.silentHunter)
                  end

                  if sData.data.reward then
                    local reward={}
                    for k,v in pairs(sData.data.reward) do
                        local item=FormatItem(v)
                        table.insert(reward,item[1])
                        G_addPlayerAward(item[1].type,item[1].key,item[1].id,item[1].num,nil,true)
                    end
                    G_showRewardTip(reward,true)
                  end
                  self:refresh()
                end
              end
              socketHelper:acSilentHunterReq_taskDraw(valueTb.key,callBack)

            end
          end
          local rewardItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",rewardTiantang,nil,getlocal("daily_scene_get"),25)
          -- rewardItem:setScale(0.8)
          local rewardBtn=CCMenu:createWithItem(rewardItem);
          rewardBtn:setTouchPriority(-(self.layerNum-1)*20-2);
          rewardBtn:setPosition(ccp(backSprie:getContentSize().width-90,backSprie:getContentSize().height/2-20))
          backSprie:addChild(rewardBtn)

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

function acSilentHunterTab2:showRewardDialog(rewardlist,layerNum,fqNum)
  require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
  local titleStr=getlocal("activity_wheelFortune4_reward")
  local content={}
  for k,v in pairs(rewardlist) do
    table.insert(content,{award=v})                        
  end
  local rewardPromptStr=nil
  if fqNum and fqNum~=0 then
    rewardPromptStr=getlocal("activity_openyear_fetFQNum_des",{fqNum})
  end
  local newTitleSpStr = "openYear_award_title_bkg.png"
  acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,560),CCRect(130,50,1,1),titleStr,rewardPromptStr,nil,content,false,layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false,newTitleSpStr)
end

function acSilentHunterTab2:refresh()
  if self.tv then
    self.taskTb=acSilentHunterVoApi:getCurrentTaskState()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
  end
end

function acSilentHunterTab2:tick()
end

function acSilentHunterTab2:dispose( )
    self.layerNum=nil
end