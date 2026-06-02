#/bin/bash

export JAVA_HOME="/home/cliente/jdk8"
export STACK_HOME="/home/cliente/stacks"
export LOG_HOME="/home/cliente/stacks/log"
export comandoJStack="$JAVA_HOME/bin/./jstack"
export prefixoArquivo="stackWF"
export prefixoLOG="log"
export processoWF=$(ps ax | grep Wildfly_8526 | grep java | awk '{print $1}')

export param1=$1
export param2=$2
export param3=$3
export param4=$4
export param5=$5

source /home/cliente/.bash_profile

limparAntigos(){

  if [ "$param1" != "nodel" ] && [ "$param2" != "nodel" ] && [ "$param3" != "nodel" ]; then
    if [ -e $STACK_HOME/$prefixoArquivo* ]; then
      rm $STACK_HOME/$prefixoArquivo*
    fi
  fi

}

gerarStack(){

  export dataAtual=$(date +"%Y-%m-%d_%H%M%S")
  export arquivoWF=$prefixoArquivo\_$dataAtual.txt
  $comandoJStack $processoWF > $arquivoWF

}

viewStack(){

  gerarStack
  vi $arquivoWF

}

countStack(){
  
  gerarStack
  echo -ne "TOTAL: "
  grep -c 'java.lang.Thread.State:' $arquivoWF
  echo -ne "RUNNABLE: "
  grep -c 'java.lang.Thread.State: RUNNABLE' $arquivoWF
  echo -ne "BLOCKED: "
  grep -c 'java.lang.Thread.State: BLOCKED' $arquivoWF
  echo -ne "TIMED_WAIT: "
  grep -c 'java.lang.Thread.State: TIMED_WAITING' $arquivoWF
  echo -ne "WAITING: "
  grep -c 'java.lang.Thread.State: WAITING' $arquivoWF
  echo ""
  echo "Pressione ENTER para voltar ao menu..."
  read voltar

}

stackLog(){

  export dataAtual=$(date +"%Y-%m-%d_%H%M%S")
  export stackLOG=$prefixoLOG\_$dataAtual.txt
  export arquivoResumoLOG=Status\_$prefixoLOG\_$dataAtual.txt
  export log=$LOG_HOME/$arquivoResumoLOG

  $comandoJStack $processoWF > $LOG_HOME/$stackLOG

  echo "Análise de ambiente do Wildfly Producao" >> $log
  echo "Nome do arquivo de JStack: $LOG_HOME/$stackLOG" >> $log

  echo "" >> $log
  echo "" >> $log
  echo "--------------------------------------" >> $log
  echo "Resumo de Threads" >> $log
  echo "--------------------------------------" >> $log
  echo -ne "TOTAL: " >> $log
  grep -c 'java.lang.Thread.State:' $LOG_HOME/$stackLOG >> $log
  echo -ne "RUNNABLE: " >> $log
  grep -c 'java.lang.Thread.State: RUNNABLE' $LOG_HOME/$stackLOG >> $log
  echo -ne "BLOCKED: " >> $log
  grep -c 'java.lang.Thread.State: BLOCKED' $LOG_HOME/$stackLOG >> $log
  echo -ne "TIMED_WAIT: " >> $log
  grep -c 'java.lang.Thread.State: TIMED_WAITING' $LOG_HOME/$stackLOG >> $log
  echo -ne "WAITING: " >> $log
  grep -c 'java.lang.Thread.State: WAITING' $LOG_HOME/$stackLOG >> $log
  echo "" >> $log
  echo "" >> $log	

  echo "--------------------------------------" >> $log
  echo "Load average:" >> $log
  echo "--------------------------------------" >> $log
  w | grep "load average" | cut -d" " -f9- >> $log

  echo "" >> $log
  echo "" >> $log
  
  echo "--------------------------------------" >> $log
  echo "Resultado do comando top:" >> $log
  echo "--------------------------------------" >> $log
  top -H -n 1 -b >> $log

  echo "" >> $log
  echo "" >> $log
  
  echo "--------------------------------------" >> $log
  echo "Memoria:" >> $log
  echo "--------------------------------------" >> $log
  free -m >> $log
  
  echo "" >> $log
  echo "" >> $log
  
  echo "--------------------------------------" >> $log
  echo "Discos" >> $log
  echo "--------------------------------------" >> $log
  df -h >> $log
  
  echo "" >> $log
  echo "" >> $log

  echo "--------------------------------------" >> $log
  echo "Rede" >> $log
  echo "--------------------------------------" >> $log
  ifconfig >> $log
  
  echo "" >> $log
  echo "" >> $log

  echo "--------------------------------------" >> $log
  echo "JStack" >> $log
  echo "--------------------------------------" >> $log
  cat $LOG_HOME/$stackLOG >> $log
  
  rm $LOG_HOME/$stackLOG


}

lerOpcoes(){

  if [ "$param1" != "view" ] && [ "$param1" != "count" ] && [ "$param1" != "log" ] && [ "$param1" != "menu" ] ; then
    echo "Opcao desconhecida. Use como primeiro argumento: view | count | log | menu"
  else 
    case $param1 in
      view) viewStack;;
      count) countStack;;
      log) stackLog;;
      menu) menu;;
    esac
  fi

}

menu(){

    clear
    echo "--------------------------------------"
    echo "Analise de Stack do Wildfly Producao"
    echo "--------------------------------------"
    echo "Selecione uma opcao:"
    echo ""
    echo "1) Gerar e Visualizar Stack"
    echo "2) Contar Threads"
    echo "3) Gerar Log"
    echo "9) Sair"
    echo ""
    echo "--------------------------------------"
    echo -ne ".: "
  
    read opcao
  
    if [[ -z "${opcao}" ]]; then
      echo "Selecione uma opcao listada!"
    fi

    case $opcao in
      1) viewStack && menu;;
      2) countStack && menu;;
      3) stackLog && menu;;
      9) clear && exit;;
      *) echo "Opcao desconhecida!" && menu ;;
     esac

}


# Execucao

limparAntigos
lerOpcoes
