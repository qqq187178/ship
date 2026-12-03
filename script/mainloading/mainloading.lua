mainloading={
    callBack,
    needRequestCheck,
    tickHandlerIndex=-1,
    curServerName,
}

function mainloading:login(curServerName,callBack,needRequestCheck)
        self.curServerName=curServerName
        self.callBack=callBack
        self.needRequestCheck=needRequestCheck
        self:getAcessToken()

end

function mainloading:getAcessToken()
    ------以下调用http获取uid和token
        local uname,upwd,gaccount
        if G_loginType==1 then --第三方平台账号登录的界面
                if G_loginAccountType==1 then --绑定账号方式
                     uname=base.tmpUserName
                     upwd=base.tmpUserPassword
                else  --游客方式
                     uname=G_getTankUserName()
                     upwd=G_getTankUserPassWord()
                end
        elseif G_loginType==2 then --自己的账号登录的界面

                if self.needRequestCheck==true and base.loginAccountType==2 then
                     uname=G_getTankUserName()
                     upwd=G_getTankUserPassWord()
                else
                     uname=base.tmpUserName
                     upwd=base.tmpUserPassword
                     if base.loginAccountType==0 then
                         gaccount=CCUserDefault:sharedUserDefault():getStringForKey(G_local_guestAccount)
                     end
                end
        elseif G_loginType==3 then --北美rGame账号登录
            uname=G_rGameTmpPid
            upwd=G_rGameTmpPwd
        end
        

        local urlStr=G_getIsMustHttps(serverCfg.baseUrl)..serverCfg.serverTokenUrl.."?pm="

        local  accessZoneid=base.curZoneID
        if base.curOldZoneID~=nil and base.curOldZoneID~=0 and base.curOldZoneID~="0" and base.curOldZoneID~="" then
            accessZoneid=base.curOldZoneID
        end
        -- uname="MOVGA_960430"
        -- uname="MOVGA_7083015"
        -- upwd="123456"

        print("mainloading:login 111 ",uname,upwd,accessZoneid,base.curZoneID)

        local urlParm="username="..uname.."&zoneid="..accessZoneid.."&newzoneid="..base.curZoneID.."&password="..upwd.."&ts="..os.time()

        if base.efunLoginParms~=nil then
            urlParm=urlParm.."&parm="..base.efunLoginParms
        end
        
        if CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")==1 then
            urlParm=urlParm.."&local=1"
        end
        local appid=""
        if G_curPlatName() =="9003001" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            local mainChannelID=Split(thechannelid,"_")[1]

            if platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]~=nil then
                appid=platCfg.platCfgAppid[G_curPlatName().."_"..mainChannelID]
            end
        else
            if platCfg.platCfgAppid[G_curPlatName()]~=nil then
                appid=platCfg.platCfgAppid[G_curPlatName()]
            end
        end

        local platform=G_curPlatName() --平台
        local device=(G_isIOS() and "IOS" or "Android")
        local area=G_getCountry()
        if gaccount~=nil and gaccount~="" then
             urlParm=urlParm.."&gaccount="..gaccount
        end
        urlParm=urlParm.."&platform="..platform.."&device="..device.."&area="..area.."&appid="..appid.."&rayparms=1"
        print("加密前",urlParm)
        urlParm=deviceHelper:base64Encode(urlParm)
        print("截取之前",urlParm)
        print("时间戳",os.time())
        
        local qStr=string.sub(urlParm,1,2)
        
        local hStr=string.sub(urlParm,3)

        local timeStr=deviceHelper:base64Encode(os.time())
        
         urlParm=qStr..string.sub(timeStr,1,5)..hStr

        print("组合之后",urlParm)
        
        if HttpRequestHelper.URLEncode~=nil then
            urlParm=HttpRequestHelper:URLEncode(urlParm)
        end
        
        --[[
        local urlStr=serverCfg.baseUrl..serverCfg.serverTokenUrl.."?"
        
        local urlParm="username="..uname.."&zoneid="..base.curZoneID.."&password="..upwd.."&ts="..os.time()
        ]]

        urlStr=urlStr..urlParm
        
        
        

        print("发送了什么数据吗？",self.needRequestCheck,urlStr)

        local retData=G_sendHttpRequest(urlStr,"")
        print(".........sanfsofal.........")
        
              if tostring(retData)=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("timeout"),nil,200)
            G_cancleLoginLoading()

            local tmpTb={}
            tmpTb["action"]="resetLoginState"
            tmpTb["parms"]={}
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
            do
                return
            end
      end
        local ret,sData=base:checkServerData(retData,false)

        if sData==nil or sData==false then
            do return end
        end
        self.cuid=sData.uid
        local isMaintain=false

        if sData.gconfig~=nil and sData.gconfig.status==-9995 then
            G_showOverDialog()
            return
        end

        if sData.gconfig~=nil and sData.gconfig.zoneid~=nil then
           if SizeOfTable(sData.gconfig.zoneid)==0 then
              isMaintain=true

           else
              for k,v in pairs(sData.gconfig.zoneid) do
                if v==base.curZoneID then
                    isMaintain=true
                    break
                end
              end
           end
           if isMaintain and sData.gconfig~=nil and sData.gconfig.status==-9999 then
              -- sData.gconfig.st=222222222222
              -- sData.gconfig.et=666666666666
              G_cancleLoginLoading()
              if G_curPlatName()=="9006001" or G_curPlatName()=="9006002" then
                    if platCfg["platCfgUpdateUrl"][G_curPlatName()]~=nil then
                        local updateUrl=G_getFLUpdateUrl().."&uname="..uname.."&zoneid="..base.curZoneID
                        if updateUrl~=nil and updateUrl~="" then
                            local tmpTb={}
                            tmpTb["action"]="openUrl"
                            tmpTb["parms"]={}
                            tmpTb["parms"]["url"]=G_getIsMustHttps(updateUrl)
                            local cjson=G_Json.encode(tmpTb)
                            G_accessCPlusFunction(cjson)
                        end
                    end

                    do
                        return
                    end
               end
               if sData.gconfig.content~=nil and   sData.gconfig.content~="" then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),sData.gconfig.content,nil,200)
                    do
                        return
                    end
               end

               if sData.gconfig.st==0 and sData.gconfig.et==0 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sys_maintain1"),nil,200)
               else
                   local str = activityVoApi:getActivityTimeStr(sData.gconfig.st, sData.gconfig.et)
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sys_maintain2",{str}),nil,200)

               end

               do
                  return
               end
            end
            if isMaintain and sData.gconfig~=nil and sData.gconfig.status==-9998 then --重新获取服务器列表
              G_cancleLoginLoading()
               if sData.gconfig.content~=nil and   sData.gconfig.content~="" then
                    local function reloadserverlist()
                         base.getSvrConfigFromHttpSuccess=false
                         G_getServerCfgFromHttp(true)
                    end
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),sData.gconfig.content,reloadserverlist,200)
                    do
                        return
                    end
               end

            end

        end
        
        if sData.gconfig~=nil and sData.gconfig.status==-9999 then
           if sData.gconfig.st==0 and sData.gconfig.et==0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sys_maintain1"),nil,200)
           else
               local str = activityVoApi:getActivityTimeStr(sData.gconfig.st, sData.gconfig.et)
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("sys_maintain2",{str}),nil,200)

           end

           do
              return
           end
        end

        if ret==true then

                self:gameconnect()

        else --发生错误
              

              do
                 return
              end
        end
        if sData.client_ip~=nil then
            base.client_ip=sData.client_ip
        end

end

function mainloading:gameconnect()

    local function connectHandler(...)
      print("......sa...连接成功.......")
             self:loginSuccess(...)
        end
        local k1,k2=Split(self.curServerName,",")[1],Split(self.curServerName,",")[2]
        local svrTb
        for k,v in pairs(serverCfg.allserver[k1]) do
             if v.name==k2 then
                svrTb=v
             end
        end

        local ips=CCArray:create()
        local ipTbs=Split(svrTb.ip,",")
        for k,v in pairs(ipTbs) do
            ips:addObject(CCString:create(v))
        end
        
        local ports=CCArray:create()
        local portTbs=Split(svrTb.port,",")
        for k,v in pairs(portTbs) do
            ports:addObject(CCString:create(v))
        end
        
        SocketHandler:shared():rememberServer(ips,ports)
        print("......sa...连接.......")
        socketHelper:socketConnect(ipTbs[1],tonumber(portTbs[1]),connectHandler)

        self:chatconnect()
end

function mainloading:chatconnect()
                  local chatSvrTb
                if serverCfg.allChatServer[base.curCountry]~=nil then
                    for k,v in pairs(serverCfg.allChatServer[base.curCountry]) do
                         if v.name==base.curArea then
                            chatSvrTb=v
                         end
                    end
                end
                if chatSvrTb~=nil then
                    socketHelper:chatSocketConnect(chatSvrTb.ip,chatSvrTb.port) --连接聊天服务器
                end

end

function mainloading:loginSuccess(fn,ret)

        if self.callBack~=nil then
                if self.needRequestCheck==true then
                        local function    serverCheckHandler(fn,data)
                              --local sData=G_Json.decode(data)
                              local result,sData=base:checkServerData(data,false)
                              if sData~=nil and sData.ret>=0 then
                                  if tonumber(sData.uid)>0 then --登陆过，直接登陆
                                        socketHelper:userLogin(self.callBack,self.cuid)
                                        --self.callBack=nil
                                  else --没有登陆过,弹出输入角色
                                        G_cancleLoginLoading()
                                        base:cancleWait()
                                        base:cancleNetWait()
                                        loginScene:createNewRole(self.callBack,self.cuid)
                                  end
                              end
                        end
                       if G_loginType==1 or G_loginType==3 then --第三方账号登录的界面（台湾）
                                local userNm
                                if G_loginAccountType==1 then
                                     userNm=base.tmpUserName
                                else --游客方式
                                     userNm=G_getTankUserName()
                                end
                            print("#test# 北美登录 userCheck ",self.cuid,userNm)
                            socketHelper:userCheck(self.cuid,userNm,serverCheckHandler)
                       elseif G_loginType==2 then --本地账号的登陆
                            socketHelper:userCheck(self.cuid,G_getTankUserName(),serverCheckHandler)
                       end
               else
                       socketHelper:userLogin(self.callBack,self.cuid,base.tmpUserName,base.tmpUserPassword)
               end
        end
end
