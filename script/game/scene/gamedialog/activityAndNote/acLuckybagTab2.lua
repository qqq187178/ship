acLuckybagTab2 ={}
function acLuckybagTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.posTb2={
        {ccp(128, 129),ccp(129.5, 133),ccp(126.5, 128)},
        {ccp(128.5, 128.5),ccp(129, 132.5),ccp(131.5, 124.5)},
        {ccp(128.5, 128.5),ccp(128.5, 132.5),ccp(132, 124.5)}
    }
    return nc;
end

function acLuckybagTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acLuckybagTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acLuckybagTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp=CCSprite:create("public/acluckybagBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapSp:setScaleY((G_VisibleSizeHeight-180)/mapSp:getContentSize().height)
    mapSp:setAnchorPoint(ccp(0.5,1))
    mapSp:setPosition(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-160)
    self.bgLayer:addChild(mapSp)

    local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,80))
    labBkg:setAnchorPoint(ccp(0.5,1))
    labBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(labBkg)

    local descLb = GetTTFLabelWrap(getlocal("ac_luckybag_lab8"),25,CCSizeMake(labBkg:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(labBkg:getContentSize().width*0.5,labBkg:getContentSize().height*0.5))
    labBkg:addChild(descLb)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_luckybag_tab2_info3"),"\n",getlocal("ac_luckybag_tab2_info2"),"\n",getlocal("ac_luckybag_tab2_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-80,labBkg:getPositionY()-labBkg:getContentSize().height*0.5))
    self.bgLayer:addChild(menuDesc,1)

    self:initProgress()
    self:initAward()
end

function acLuckybagTab2:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  local desc=getlocal("ac_luckybag_lab7",{v[3]})
                    local reward={}
                  for m,n in pairs(v[2]) do
                      local rewardInfo=FormatItem(n)[1]
                      table.insert(reward,rewardInfo)
                  end
                  local function sortFunc2(a,b)
                        if a and b and a.index and b.index then
                            return tonumber(a.index)>tonumber(b.index)
                        end
                  end
                  table.sort(reward,sortFunc2)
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
    socketHelper:luckybag_getReportLog(callback)
end

function acLuckybagTab2:initProgress()
    local vo=acLuckybagVoApi:getAcVo()
    local posY=G_VisibleSizeHeight-300

    local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,90))
    labBkg:setAnchorPoint(ccp(0.5,0.5))
    labBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,posY+15))
    self.bgLayer:addChild(labBkg)

    local per=(vo.luck/vo.maxLuck)*100
    local percentStr=vo.luck.."/"..vo.maxLuck
    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth*0.5,posY),11,12,percentStr,"acWsjkh_proBkg.jpg","acWsjkh_pro.jpg",13,1,1)
    local timerSpriteLv=self.bgLayer:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    self.timerSpriteLv=timerSpriteLv
    self.prolb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local timerSpriteBg=self.bgLayer:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local totalWidth=timerSpriteBg:getContentSize().width
    local totalHeight=timerSpriteBg:getContentSize().height

    local eatLab = GetTTFLabel(getlocal("ac_luckybag_lab6",{1}),25)
    eatLab:setAnchorPoint(ccp(0.5,0))
    eatLab:setPosition(ccp(G_VisibleSizeWidth*0.5,posY+20))
    self.bgLayer:addChild(eatLab)
    eatLab:setColor(G_ColorYellowPro)
    self.eatLab=eatLab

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

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(self.bgLayer:getContentSize().width-110,posY-120))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))
end

function acLuckybagTab2:initAward()
    local vo=acLuckybagVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-350
    if G_isIphone5()==false then
        sy=sy+30
    end
    local sx=80
    local function awardShowFun(a1,a2,tag)
        local award=vo["pool"..tag].pool1
        local award2=vo["pool"..tag].pool2
        local award3=vo["pool"..tag].pool3
        local titleStr=getlocal("ac_luckybag_lab"..(tag+1),{1})
        local titleStr2=getlocal("ac_luckybag_lab"..(tag+1),{2})
        local titleStr3=getlocal("ac_luckybag_lab"..(tag+1),{3})
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2,titleStr3,award3)
    end

    local function freeAccHandler(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.luckybag then
              acLuckybagVoApi:updateData(sData.data.luckybag) 

              G_dadian2("ac_luckybag_"..tag,1)
              FormatItem2(sData.data.luckybag.reward,true,true)
              self:updateUI()
            end
        end
        socketHelper:luckybag_lottery("luckybag_a"..tag,realSwitchSubTab)
    end
    
    local sh=250
    local sh2=260
    if G_isIphone5()==true then
        sh=300
        sh2=280
    end
    local posTb={ccp(G_VisibleSizeWidth*0.25,sh),ccp(G_VisibleSizeWidth*0.5,sh+sh2),ccp(G_VisibleSizeWidth*0.75,sh)}
    local proNum=1
    if vo.luck>=vo.supportNeed[2] then
        proNum=2
    elseif vo.luck>=vo.supportNeed[3] then
        proNum=3
    end
    local iconTb=FormatItem(vo.candyGet)
    self.lbTb={}
    self.btnTb={}
    self.boxTb={}
    for i2=1,3 do
        local sp = LuaCCSprite:createWithSpriteFrameName("acLuckybag_itemBkg.png",function()end)
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(posTb[i2])
        self.bgLayer:addChild(sp)

        local lightSp = LuaCCSprite:createWithSpriteFrameName("acLuckybag_light.png",function()end)
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(ccp(sp:getContentSize().width*0.5,sp:getContentSize().height*0.5))
        sp:addChild(lightSp)

        local lightS2 = LuaCCSprite:createWithSpriteFrameName("acLuckybag_light.png",function()end)
        lightS2:setAnchorPoint(ccp(0.5,0.5))
        lightS2:setPosition(ccp(sp:getContentSize().width*0.5,sp:getContentSize().height*0.5))
        sp:addChild(lightS2)
        lightS2:setOpacity(0)
        self:addEff(lightSp,lightS2)

        local sp2 = LuaCCSprite:createWithSpriteFrameName("acLuckybag_item"..i2..proNum..".png",awardShowFun)
        sp2:setAnchorPoint(ccp(0.5,0.5))
        sp2:setTag(i2)
        sp2:setTouchPriority(-(self.layerNum-1)*20-3)
        sp2:setPosition(self.posTb2[i2][proNum])
        sp:addChild(sp2)
        self.boxTb[i2]=sp2

        local openBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",freeAccHandler,i2,getlocal("ac_luckybag_lab5"),25)
        openBtn:setAnchorPoint(ccp(0.5,0.6))
        self.btnTb[i2]=openBtn
        local openMenu=CCMenu:createWithItem(openBtn);
        openMenu:setPosition(ccp(sp:getContentSize().width*0.5,0))
        openMenu:setTouchPriority(-(self.layerNum-1)*20-4);
        sp:addChild(openMenu,2)

        local lb=GetTTFLabel("",30)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(sp2:getContentSize().width-10,5))
        sp2:addChild(lb)
        self.lbTb[i2]=lb
    end
end

function acLuckybagTab2:addEff(img,img2)
    local function playEndCallback()
        self:addEff(img2,img)
    end
    local timeNum=3
    img:setScale(0.6)
    img:setOpacity(255)
    local scaleTo = CCScaleTo:create(timeNum,1.6)
    local rotateBy = CCRotateBy:create(timeNum,60)
    local fadeOut=CCFadeOut:create(timeNum)

    local carray1=CCArray:create()
    carray1:addObject(scaleTo)
    carray1:addObject(rotateBy)
    carray1:addObject(fadeOut)
    local spawn1=CCSpawn:create(carray1)
    local acArr11=CCArray:create()
    acArr11:addObject(spawn1)
    local seq11=CCSequence:create(acArr11)
    img:runAction(seq11)


    local delayTime = CCDelayTime:create(timeNum*0.5)
    local callFunc=CCCallFuncN:create(playEndCallback)

    local carray2=CCArray:create()
    carray2:addObject(delayTime)
    carray2:addObject(callFunc)
    local seq22=CCSequence:create(carray2)
    img:runAction(seq22)
end

function acLuckybagTab2:updateUI()
    local acVo = acLuckybagVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            local vo=acLuckybagVoApi:getAcVo()
            local proNum=1
            if vo.luck>=vo.supportNeed[3] then
                proNum=3
            elseif vo.luck>=vo.supportNeed[2] then
                proNum=2
            end
            --box
            for i2=1,3 do
                self.boxTb[i2]:initWithSpriteFrameName("acLuckybag_item"..i2..proNum..".png")
            end
            --progress
            local per=(vo.luck/vo.maxLuck)*100
            local percentStr=vo.luck.."/"..vo.maxLuck
            self.timerSpriteLv:setPercentage(per)
            self.prolb:setString(percentStr)

            self.eatLab:setString(getlocal("ac_luckybag_lab6",{proNum}))
            --box
            self.btnTb[1]:setEnabled(false)
            self.btnTb[2]:setEnabled(false)
            self.btnTb[3]:setEnabled(false)

            self.lbTb[1]:setString("x"..vo.luckybag_a1)
            self.lbTb[2]:setString("x"..vo.luckybag_a2)
            self.lbTb[3]:setString("x"..vo.luckybag_a3)
            if vo.luckybag_a1>0 then
                self.btnTb[1]:setEnabled(true)
            end
            if vo.luckybag_a2>0 then
                self.btnTb[2]:setEnabled(true)
            end
            if vo.luckybag_a3>0 then
                self.btnTb[3]:setEnabled(true)
            end
        end
    end
end

-- 完成活跃1任务的人数。（ac_kuanianfudai_1）
-- 完成活跃2任务的人数。（ac_kuanianfudai_2）
-- 完成消费任务的人数。（ac_kuanianfudai_3）
-- 完成充值任务的人数。（ac_kuanianfudai_4）
-- 福袋升至2级的人数。（ac_kuanianfudai_5）
-- 福袋升至3级的人数。（ac_kuanianfudai_6）


